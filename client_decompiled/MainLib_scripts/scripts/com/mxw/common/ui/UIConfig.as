package com.mxw.common.ui
{
   import com.mxw.common.tools.LangUtil;
   
   public class UIConfig
   {
      
      public static var effectSwitchOptions:Object;
      
      public static var effectSwitchValue:Object;
      
      public static var effectSwitchFollow:Object;
      
      public static var otherShenqiData:Array;
      
      public static var isSaveOrTakeItem:Boolean;
      
      public static var isShangjiaItem:Boolean;
      
      public static var isEnableMove:Boolean;
      
      public static var otherLingQiData:Array;
      
      public static var otherRenJuData:Array;
      
      public static var prizeLoginDateState:Object;
      
      public static var saveOrTakeValidateFun:Function;
      
      public static var rankEquipData:Array;
      
      public static var fudaiType:int;
      
      public static var isShuangxiupane:Boolean;
      
      public static var saleValidateFun:Function;
      
      public static var clearCd_status:Object;
      
      public static var prizeViewGiftStateIndex:int;
      
      public static var isDropItem:Boolean;
      
      public static var prizeCheckInData:Object;
      
      public static var dropValidateFun:Function;
      
      public static var prizeOnlineData:Object;
      
      public static var prizeUpdateLevelupGiftStateIndex:int;
      
      public static var otherEquipData:Array;
      
      public static var isDestoryItem:Boolean;
      
      public static var xianfa_status:Object;
      
      public static var otherHunjieData:Array;
      
      public static var isclearCd_clew:Boolean;
      
      public static var yuelishenfu_status:Object;
      
      public static var clearCd_yuanbaoCount:int;
      
      public static var isSaleItem:Boolean;
      
      public static var otherCharData:Object;
      
      public static var isTroopSearchPane:Boolean;
      
      public static var yuelishenfu_status_yueli:Object;
      
      public static var effectSwitchPendingPopup:int = 0;
      
      public static var lingQiEffectPulseEnabled:Boolean = false;
      
      public static var lingQiEffectGlowEnabled:Boolean = false;
      
      public static var lingQiEffectSweepEnabled:Boolean = false;
      
      public static var lingQiEffectSparkleEnabled:Boolean = false;
      
      public static var lingQiEffectTrailEnabled:Boolean = false;
      
      public static var lingQiEffectAuraEnabled:Boolean = false;
      
      public static var lingQiEffectParticlesEnabled:Boolean = false;
      
      public static var lingQiEffectOutlineEnabled:Boolean = false;
      
      public static var lingQiEffectEmberEnabled:Boolean = false;
      
      public static var lingQiEffectMistEnabled:Boolean = false;
      
      public static var lingQiEffectDualSweepEnabled:Boolean = false;
      
      public static var lingQiEffectRippleEnabled:Boolean = false;
      
      public static var lingQiColorData:Array = [{
         "id":0,
         "redMul":1,
         "greenMul":1,
         "blueMul":1,
         "alphaMul":0.7,
         "redOffset":0,
         "greenOffset":0,
         "blueOffset":0,
         "alphaOffset":0
      },{
         "id":1,
         "redMul":1.18,
         "greenMul":0.82,
         "blueMul":0.82,
         "alphaMul":0.7,
         "redOffset":42,
         "greenOffset":0,
         "blueOffset":0,
         "alphaOffset":0
      },{
         "id":2,
         "redMul":1.22,
         "greenMul":0.74,
         "blueMul":0.68,
         "alphaMul":0.7,
         "redOffset":58,
         "greenOffset":8,
         "blueOffset":4,
         "alphaOffset":0
      },{
         "id":3,
         "redMul":1.2,
         "greenMul":0.92,
         "blueMul":0.72,
         "alphaMul":0.7,
         "redOffset":54,
         "greenOffset":24,
         "blueOffset":0,
         "alphaOffset":0
      },{
         "id":4,
         "redMul":1.18,
         "greenMul":1.02,
         "blueMul":0.66,
         "alphaMul":0.7,
         "redOffset":52,
         "greenOffset":30,
         "blueOffset":0,
         "alphaOffset":0
      },{
         "id":5,
         "redMul":1.14,
         "greenMul":1.1,
         "blueMul":0.72,
         "alphaMul":0.7,
         "redOffset":46,
         "greenOffset":34,
         "blueOffset":4,
         "alphaOffset":0
      },{
         "id":6,
         "redMul":1.08,
         "greenMul":1.18,
         "blueMul":0.76,
         "alphaMul":0.7,
         "redOffset":26,
         "greenOffset":46,
         "blueOffset":8,
         "alphaOffset":0
      },{
         "id":7,
         "redMul":1.16,
         "greenMul":1.16,
         "blueMul":1.16,
         "alphaMul":0.7,
         "redOffset":26,
         "greenOffset":26,
         "blueOffset":26,
         "alphaOffset":0
      },{
         "id":8,
         "redMul":0.7,
         "greenMul":0.7,
         "blueMul":0.7,
         "alphaMul":0.7,
         "redOffset":0,
         "greenOffset":0,
         "blueOffset":0,
         "alphaOffset":0
      },{
         "id":9,
         "redMul":0.82,
         "greenMul":0.96,
         "blueMul":1.18,
         "alphaMul":0.7,
         "redOffset":0,
         "greenOffset":18,
         "blueOffset":60,
         "alphaOffset":0
      },{
         "id":10,
         "redMul":0.76,
         "greenMul":1.08,
         "blueMul":1.08,
         "alphaMul":0.7,
         "redOffset":0,
         "greenOffset":34,
         "blueOffset":34,
         "alphaOffset":0
      },{
         "id":11,
         "redMul":0.86,
         "greenMul":1.14,
         "blueMul":1,
         "alphaMul":0.7,
         "redOffset":0,
         "greenOffset":42,
         "blueOffset":18,
         "alphaOffset":0
      },{
         "id":12,
         "redMul":0.68,
         "greenMul":0.9,
         "blueMul":1.22,
         "alphaMul":0.7,
         "redOffset":0,
         "greenOffset":28,
         "blueOffset":60,
         "alphaOffset":0
      },{
         "id":13,
         "redMul":0.78,
         "greenMul":0.82,
         "blueMul":1.18,
         "alphaMul":0.7,
         "redOffset":12,
         "greenOffset":20,
         "blueOffset":58,
         "alphaOffset":0
      },{
         "id":14,
         "redMul":1.06,
         "greenMul":0.84,
         "blueMul":1.18,
         "alphaMul":0.7,
         "redOffset":28,
         "greenOffset":0,
         "blueOffset":52,
         "alphaOffset":0
      },{
         "id":15,
         "redMul":1.1,
         "greenMul":0.78,
         "blueMul":1.14,
         "alphaMul":0.7,
         "redOffset":36,
         "greenOffset":0,
         "blueOffset":60,
         "alphaOffset":0
      },{
         "id":16,
         "redMul":1.18,
         "greenMul":0.8,
         "blueMul":1.02,
         "alphaMul":0.7,
         "redOffset":50,
         "greenOffset":0,
         "blueOffset":28,
         "alphaOffset":0
      },{
         "id":17,
         "redMul":1.2,
         "greenMul":0.88,
         "blueMul":1.1,
         "alphaMul":0.7,
         "redOffset":54,
         "greenOffset":24,
         "blueOffset":42,
         "alphaOffset":0
      },{
         "id":18,
         "redMul":1.16,
         "greenMul":0.72,
         "blueMul":0.9,
         "alphaMul":0.7,
         "redOffset":52,
         "greenOffset":8,
         "blueOffset":32,
         "alphaOffset":0
      },{
         "id":19,
         "redMul":1.18,
         "greenMul":0.86,
         "blueMul":0.82,
         "alphaMul":0.7,
         "redOffset":48,
         "greenOffset":18,
         "blueOffset":12,
         "alphaOffset":0
      },{
         "id":20,
         "redMul":0.86,
         "greenMul":1.14,
         "blueMul":0.86,
         "alphaMul":0.7,
         "redOffset":16,
         "greenOffset":48,
         "blueOffset":16,
         "alphaOffset":0
      },{
         "id":21,
         "redMul":0.8,
         "greenMul":1.2,
         "blueMul":0.7,
         "alphaMul":0.7,
         "redOffset":18,
         "greenOffset":56,
         "blueOffset":0,
         "alphaOffset":0
      },{
         "id":22,
         "redMul":0.72,
         "greenMul":1.12,
         "blueMul":0.78,
         "alphaMul":0.7,
         "redOffset":0,
         "greenOffset":42,
         "blueOffset":16,
         "alphaOffset":0
      },{
         "id":23,
         "redMul":0.68,
         "greenMul":1.18,
         "blueMul":0.84,
         "alphaMul":0.7,
         "redOffset":0,
         "greenOffset":54,
         "blueOffset":26,
         "alphaOffset":0
      },{
         "id":24,
         "redMul":0.66,
         "greenMul":1.1,
         "blueMul":1.06,
         "alphaMul":0.7,
         "redOffset":0,
         "greenOffset":44,
         "blueOffset":36,
         "alphaOffset":0
      },{
         "id":25,
         "redMul":0.68,
         "greenMul":1.02,
         "blueMul":1.18,
         "alphaMul":0.7,
         "redOffset":0,
         "greenOffset":34,
         "blueOffset":56,
         "alphaOffset":0
      },{
         "id":26,
         "redMul":0.72,
         "greenMul":0.98,
         "blueMul":1.16,
         "alphaMul":0.7,
         "redOffset":0,
         "greenOffset":26,
         "blueOffset":50,
         "alphaOffset":0
      },{
         "id":27,
         "redMul":0.84,
         "greenMul":0.9,
         "blueMul":1.12,
         "alphaMul":0.7,
         "redOffset":10,
         "greenOffset":18,
         "blueOffset":46,
         "alphaOffset":0
      },{
         "id":28,
         "redMul":1.08,
         "greenMul":1.08,
         "blueMul":1.08,
         "alphaMul":0.7,
         "redOffset":20,
         "greenOffset":20,
         "blueOffset":24,
         "alphaOffset":0
      },{
         "id":29,
         "redMul":0.84,
         "greenMul":0.84,
         "blueMul":0.84,
         "alphaMul":0.7,
         "redOffset":12,
         "greenOffset":12,
         "blueOffset":12,
         "alphaOffset":0
      },{
         "id":30,
         "redMul":1.12,
         "greenMul":1.06,
         "blueMul":0.88,
         "alphaMul":0.7,
         "redOffset":38,
         "greenOffset":24,
         "blueOffset":8,
         "alphaOffset":0
      },{
         "id":31,
         "redMul":1.08,
         "greenMul":0.92,
         "blueMul":0.74,
         "alphaMul":0.7,
         "redOffset":42,
         "greenOffset":18,
         "blueOffset":0,
         "alphaOffset":0
      },{
         "id":32,
         "redMul":1,
         "greenMul":0.88,
         "blueMul":0.68,
         "alphaMul":0.7,
         "redOffset":36,
         "greenOffset":14,
         "blueOffset":0,
         "alphaOffset":0
      }];
      
      public static const FACE_WINDOW:String = "com.mxw.uifl.controls.FaceWindow2";
      
      public static const CHAT_SELECT_WHISPER_WINDOW:String = "chatSelectWhisperWindow";
      
      public static const CHARACTER_INFO_WINDOW:String = "characterInfoWindow";
      
      public static const CHARACTER_AUTO_DISTRIBUTE_WINDOW:String = "characterAutoDistributeWindow";
      
      public static const ITEM_FRAME:String = "itemFrame";
      
      public static const SKILL_FRAME:String = "skillFrame";
      
      public static const SYSTEM_CONFIG_WINDOW:String = "systemConfigWindow";
      
      public static const KEYBOARD_FRAME:String = "keyboardFrame";
      
      public static const QUEST_WINDOW:String = "questWindow";
      
      public static const PLAYER_LIST_FRAME:String = "playerListFrame";
      
      public static const TROOP_WINDOW:String = "com.mxw.uifl.controls.troop.TroopWindow2";
      
      public static const FAMILY_WINDOW:String = "familyWindow";
      
      public static const TROOP_HP_WINDOW:String = "troopHPWindow";
      
      public static const CASH_SHOP_WINDOW:String = "cashShopWindow";
      
      public static const CHANGE_CHANNEL_FRAME:String = "changeChannelFrame";
      
      public static const CASH_SHOP_COUPON_WINDOW:String = "cashShopCouponWindow";
      
      public static const MESSAGE_FRAME:String = "messageFrame";
      
      public static const MESSAGE_DETAIL_FRAME:String = "messageDetailFrame";
      
      public static const GUEST_BOOK_WINDOW:String = "guestBookWindow";
      
      public static const SELECT_PLAYER_WINDOW_F:String = "com.mxw.uifl.controls.SelectPlayerWindow";
      
      public static const SELECT_INFO_WINDOW:String = "com.mxw.uifl.controls.SelectInfoWindow";
      
      public static const COPY_WINDOW:String = "com.mxw.uifl.controls.copy.CopyWindow";
      
      public static const XIULIAN_WINDOW:String = "com.mxw.uifl.controls.copy.XiuLianWindow";
      
      public static const GU_WAN_SHOU_JI_WINDOW_F:String = "com.mxw.uifl.controls.guwan.GuwanshoujiWindow";
      
      public static const REMIT_COPY_WINDOW_F:String = "com.mxw.uifl.controls.copy.RemitCopyWindow";
      
      public static const REMIT_3V3_WINDOW_F:String = "com.mxw.uifl.controls.copy.RemitCopyWindow";
      
      public static const SUCCESS_WINDOW_F:String = "com.mxw.uifl.controls.success.SuccessWindow";
      
      public static const EFFOR_DESIGNATION_WINDOW:String = "com.mxw.uifl.controls.effort.EfforDesignationWindow";
      
      public static const DA_CHENG_EFFOR_WINDOW:String = "com.mxw.uifl.controls.effort.DachengEfforWindow";
      
      public static const XIN_FA_WINDOW_F:String = "com.mxw.uifl.controls.XinfaWindow";
      
      public static const TREASURE_BOX_WINDOW_F:String = "com.mxw.uifl.controls.TreasureBoxWindow";
      
      public static const SHUANG_XIU_WINDOW_F:String = "com.mxw.uifl.controls.ShuangxiuWindow";
      
      public static const YAO_QING_SHUANG_XIU_WINDOW_F:String = "com.mxw.uifl.controls.YaoqingShuangxiuWindow";
      
      public static const SELECT_PLAYER_WINDOW_IN_SHUANG_XIU_WINDOW_F:String = "com.mxw.uifl.controls.SelectPlayerWindowInShuangxiuWindow";
      
      public static const REMIT_MAP_WINDOW_F:String = "com.mxw.uifl.controls.RemitMapWindow";
      
      public static const BI_GUAN_WINDOW_F:String = "com.mxw.uifl.biguan.BiGuanWindow";
      
      public static const DETAILS_WINDOW_F:String = "DetailsWindowF";
      
      public static const CHAR_WINDOW_F:String = "com.mxw.uifl.controls.char.CharWindow2";
      
      public static const CHAR_OTHER_WINDOW_F:String = "com.mxw.uifl.controls.char.CharOtherWindow2";
      
      public static const SHOP_WINDOW2_F:String = "com.mxw.uifl.controls.ShopWindow2";
      
      public static const MEND_ETC_WINDOW:String = "com.mxw.uifl.controls.MendEtcWindow";
      
      public static const STORAGE_WINDOW2:String = "com.mxw.uifl.controls.StorageWindow2";
      
      public static const TRADE_WINDOW_F:String = "com.mxw.uifl.controls.TradeWindow2";
      
      public static const SUI_SHEN_PET:String = "com.mxw.uifl.controls.pet.SuiShenPet";
      
      public static const TROOP_HP_PANE_F:String = "com.mxw.uifl.controls.troop.TroopHPPane";
      
      public static const CASH_SHOP_WINDOW2_F:String = "com.mxw.uifl.controls.cashShop.CashShopWindow2";
      
      public static const ITEM_WINDOW2_F:String = "com.mxw.uifl.controls.ItemWindow2";
      
      public static const SELECT_GIFT_WINDOW:String = "com.mxw.uifl.controls.SelectGiftWindow";
      
      public static const CHOICE_LIBAO_WINDOW:String = "com.mxw.uifl.controls.ChoiceLibaoWindow";
      
      public static const ENLARGE_WINDOW_F:String = "com.mxw.uifl.controls.EnlargeWindow";
      
      public static const SKILL_WINDOW_F:String = "SkillWindowF";
      
      public static const OTHER_SKILL_WINDOW:String = "com.mxw.uifl.controls.skill.OtherSkillWindow";
      
      public static const SYSTEM_CONFIG_WINDOW_F:String = "SystemConfigWindowF";
      
      public static const KEYBOARD_FRAME_F:String = "KeyboardFrameF";
      
      public static const MQUESTION_WINDOW:String = "com.mxw.uifl.controls.MQuestionWindow";
      
      public static const CHANNEL_LIST_WINDOW:String = "com.mxw.uifl.controls.component.ChannelListWindow";
      
      public static const FRIEND_WINDOW:String = "com.mxw.uifl.controls.friends.FriendWindow2";
      
      public static const STALL_WINDOW:String = "com.mxw.uifl.controls.stall.StallWindow";
      
      public static const STALL_LIST_WINDOW:String = "com.mxw.uifl.controls.stall.StallListWindow";
      
      public static const AUCTION_WINDOW:String = "com.mxw.uifl.controls.auction.AuctionWindow";
      
      public static const AUCTION_BID_WINDOW:String = "com.mxw.uifl.controls.auction.AuctionBidWindow";
      
      public static const PET_WINDOW:String = "com.mxw.uifl.controls.pet.PetWindow";
      
      public static const EQUIP_STRENGTH_WINDOW:String = "com.mxw.uifl.controls.equip.EquipStrengthWindow";
      
      public static const BEASTBADGE_CREATE_WINDOW:String = "com.mxw.uifl.controls.beastBadge.BeastBadgeWindow";
      
      public static const JI_NENG_COMPOSITE_WINDOW:String = "com.mxw.uifl.controls.equip.JiNengCompositeWindow";
      
      public static const STONE_WINDOW:String = "com.mxw.uifl.controls.equip.StoneWindow";
      
      public static const STONE_CARRY_WINDOW:String = "com.mxw.uifl.controls.equip.StoneCarryWindow";
      
      public static const GUA_JI_SETTING_WINDOW:String = "com.mxw.uifl.controls.guaji.GuaJiSettingWindow";
      
      public static const WASH_POINT_WINDOW_F:String = "com.mxw.uifl.controls.washPoint.WashPointWindow";
      
      public static const PRIZE_WINDOW_F:String = "com.mxw.uifl.controls.prize.PrizeWindow2";
      
      public static const PRIZE_VIEW_BAR:String = "com.mxw.uifl.controls.prize.PrizeViewBar";
      
      public static const PRIZE_VIEW_DETAIL_WINDOW:String = "com.mxw.uifl.controls.prize.PrizeViewDetailWindow";
      
      public static const PRIZE_CODE_WIDNOW:String = "com.mxw.uifl.controls.prize.PrizeCodeWidnow";
      
      public static const RANK_WINDOW_F:String = "RankWindowF";
      
      public static const RANK_WINDOW_2:String = "com.mxw.uifl.controls.rank2.RankWindow2";
      
      public static const PET_INFO_WINDOW:String = "com.mxw.uifl.controls.pet.PetInfoWindow";
      
      public static const WANG_BOSS_WINDOW:String = "com.mxw.uifl.controls.wangBoss.WangBossWindow";
      
      public static const WORLD_BOSS_WINDOW:String = "com.mxw.uifl.controls.worldBoss.WorldBossWindow";
      
      public static const TOWER_WINDOW:String = "com.mxw.uifl.controls.tower.TowerWindow";
      
      public static const TOWER_CHALLENGE_HUD:String = "com.mxw.uifl.controls.tower.TowerChallengeHud";
      
      public static const TOWER_RECORDS_WINDOW:String = "com.mxw.uifl.controls.tower.TowerRecordsWindow";
      
      public static const BOUNTY_WINDOW:String = "com.mxw.uifl.controls.bounty.BountyWindow";
      
      public static const BOUNTY_SEARCH_WINDOW:String = "com.mxw.uifl.controls.bounty.BountySearchWindow";
      
      public static const QUEST_ITEM_HAND_WINDOW:String = "com.mxw.uifl.controls.QuestItemHandWindow";
      
      public static const ACTIVITY_WINDOW:String = "com.mxw.uifl.controls.activity.ActivityWindow";
      
      public static const ACTIVITY_TASK_WINDOW:String = "com.mxw.uifl.controls.activityTask.ActivityTaskWindow";
      
      public static const DISTIL_ZQ_WINDOW:String = "com.mxw.uifl.controls.DistilZQWindow";
      
      public static const DAILY_QUEST_WINDOW:String = "com.mxw.uifl.controls.component.DailyQuestWindow";
      
      public static const BUTTONS_WINDOW_F:String = "com.mxw.uifl.controls.ButtonsWindow";
      
      public static const MAP_NAME_PANE:String = "com.mxw.uifl.controls.MapNamePane";
      
      public static const WORLD_MAP_2:String = "com.mxw.uifl.controls.worldMap.WorldMap2";
      
      public static const SELECT_PLAYER_1:String = "selectPlayerWindowInChatPane";
      
      public static const SELECT_PLAYER_2:String = "selectPlayerWindowInTroopWindow";
      
      public static const DANBEI_LINGQU:String = "danbeiLingqu";
      
      public static const SHUANGBEI_LINGQU:String = "shuangbeiLingqu";
      
      public static const LINGQU_BIGUAN_SHOUYI:String = "com.mxw.uifl.biguan.LingquBiguanShouyi";
      
      public static const ITEM_INFO_WINDOW:String = "com.mxw.uifl.controls.ItemInfoWindow";
      
      public static const MY_STALL_WINDOW:String = "myStallWindow";
      
      public static const OTHER_STALL_WINDOW:String = "otherStallWindow";
      
      public static const BUY_EQP_WINDOW_F:String = "com.mxw.uifl.biguan.BuyEqpWindow";
      
      public static const SINGLE_MODECOPY_WINDOW_F:String = "com.mxw.uifl.controls.copy.SingleModeCopyWindow";
      
      public static const COPY_FINISH_WINDOW_F:String = "com.mxw.uifl.controls.copy.CopyFinishWindow";
      
      public static const BAI_LIAN_WINDOW_F:String = "com.mxw.uifl.controls.copy.BailianWindow";
      
      public static const ELITE_COPY_WINDOW_F:String = "com.mxw.uifl.controls.copy.EliteCopyWindow";
      
      public static const FAMILLY_LIST_WINDOW:String = "com.mxw.uifl.controls.familly.FamillyListWindow";
      
      public static const FAMILLY_CREATE_WINDOW:String = "com.mxw.uifl.controls.familly.FamillyCreateWindow";
      
      public static const FAMILLY_GONG_XIAN_WINDOW:String = "com.mxw.uifl.controls.familly.FamillyGongXianWindow";
      
      public static const FAMILLY_MEMBERS_WINDOW:String = "com.mxw.uifl.controls.familly.FamillyMembersWindow";
      
      public static const FAMILLY_UPGRADE_WINDOW:String = "com.mxw.uifl.controls.familly.FamillyUpgradeWindow";
      
      public static const FAMILLY_UI_WINDOW:String = "com.mxw.uifl.controls.familly.FamillyWindow";
      
      public static const SEARCH_PLAYER_WINDOW:String = "com.mxw.uifl.controls.familly.SearchPlayerWindow";
      
      public static const ZHU_GONG_LING_WINDOW:String = "com.mxw.uifl.controls.familly.ZhuGongLingWindow";
      
      public static const ZHU_GONG_MONEY_WINDOW:String = "com.mxw.uifl.controls.familly.ZhuGongMoneyWindow";
      
      public static const FAMILLY_FLAG_HELP_WINDOW:String = "com.mxw.uifl.controls.familly.FamillyFlagHelpWindow";
      
      public static const FAMILLY_FLAG_WINDOW:String = "com.mxw.uifl.controls.familly.FamillyFlagWindow";
      
      public static const FAMILLY_PET_WINDOW:String = "com.mxw.uifl.controls.familly.FamillyPetWindow";
      
      public static const FAMILLY_PETFINISH_WINDOW:String = "com.mxw.uifl.controls.familly.FamillyPetFinishWindow";
      
      public static const POPUP_TIP_PANE:String = "com.mxw.uifl.controls.PopupTipPane";
      
      public static const PKPane:String = "com.mxw.uifl.controls.PKModePane";
      
      public static const SHOW_SHENQI_PVP_TIME:String = "com.mxw.uifl.controls.ShowShenQiPvpTime";
      
      public static const SHOW_LINGDANG_ZHANCHANG_TIME:String = "com.mxw.uifl.controls.ShowShenQiPvpTime";
      
      public static const PetSkillResetWindow:String = "com.mxw.uifl.controls.pet.PetSkillResetWindow";
      
      public static const PetSkillSelectWindow:String = "com.mxw.uifl.controls.pet.PetSkillSelectWindow";
      
      public static const REFRESH_WINDOW:String = "com.mxw.uifl.controls.RefreshWindow";
      
      public static const CLEAR_UP_CD_WINDOW:String = "com.mxw.uifl.biguan.ClearUpCdWindow";
      
      public static const XIUXING_VIEW_BAR_WINDOW:String = "com.mxw.uifl.biguan.XiuxingViewBar";
      
      public static const XIANFA_VIEW_BAR_WINDOW:String = "com.mxw.uifl.biguan.XianfaViewBar";
      
      public static const XIANFA_OK_WINDOW:String = "com.mxw.uifl.biguan.XianfaClewWindow";
      
      public static const XIUXING_TIWEN_WINDOW2:String = "com.mxw.uifl.biguan.TiwenWindow2";
      
      public static const YU_LIAN_JIN_JIW_WINDOW:String = "com.mxw.uifl.controls.equip.YuLianJinJieWindow";
      
      public static const THROUGH_SHOU_LI_JIAN_WINDOW:String = "com.mxw.uifl.controls.jingMai.ThroughShouLiJianWindow";
      
      public static const SHOU_LI_JIAN_TI_SHENG_WINDOW:String = "com.mxw.uifl.controls.jingMai.ShouLiJianTiShengWindow";
      
      public static const EQUIP_REPAIR_WINDOW:String = "com.mxw.uifl.controls.equip.EquipRepairWindow";
      
      public static const TRANSFORM_CARD_SWAP_WINDOW:String = "com.mxw.uifl.controls.equip.TransformCardSwapWindow";
      
      public static const EXCHAGE_SHOP_WINDOW:String = "com.mxw.uifl.controls.exchangeShop.ExchangeShopWindow";
      
      public static const LIAO_LI_MADE_WINDOW:String = "com.mxw.uifl.controls.equip.LiaoLiMadeWindow";
      
      public static const MENG_HUAN_PROP_RESET_WINDOW:String = "com.mxw.uifl.controls.equip.MengHuanPropResetWindow";
      
      public static const PET_QIANLI_TISHENG_WINDOW:String = "com.mxw.uifl.controls.equip.PetQianLiTiShengWindow";
      
      public static const YUELI_SHENFU_WINDOW:String = "com.mxw.uifl.controls.yueliShenfu.YueliShenfuWindow";
      
      public static const YI_ZHI_STUDY_WINDOW:String = "com.mxw.uifl.controls.yiZhi.YiZhiStudyWindow";
      
      public static const YI_ZHI_PACK_WINDOW:String = "com.mxw.uifl.controls.yiZhi.YiZhiPackWindow";
      
      public static const YI_ZHI_INTRODUCE_WINDOW:String = "com.mxw.uifl.controls.yiZhi.YiZhiIntroduceWindow";
      
      public static const WEISHOU_LAIXI_WINDOW:String = "com.mxw.uifl.controls.WeishoulaixiWindow";
      
      public static const KUA_FU_PACKAGE:String = "com.mxw.uifl.controls.kuafu.KuaFuPackage";
      
      public static const BATTLE_RULE_WINDOW:String = "com.mxw.uifl.controls.kuafu.BattleRuleWindow";
      
      public static const KUA_FU_SERVERLIST_WINDOW:String = "com.mxw.uifl.controls.kuafu.KuaFuServerListWindow";
      
      public static const VIP_WINDOW:String = "com.mxw.uifl.controls.vip.VIPWindow";
      
      public static const KUA_FU_ACTIVITY_WINDOW:String = "com.mxw.uifl.controls.kuafu.KuaFuActivityWindow";
      
      public static const NINJA_3V3_WINDOW:String = "com.mxw.uifl.controls.ninja3v3.Ninja3v3Window";
      
      public static const NINJA_3V3_BATTLE_WINDOW:String = "com.mxw.uifl.controls.ninja3v3.Ninja3v3BattleWindow";
      
      public static const NINJA_3V3_RESULT_WINDOW:String = "com.mxw.uifl.controls.ninja3v3.Ninja3v3ResultWindow";
      
      public static const NINJA_3V3_CHALLENGE_WINDOW:String = "com.mxw.uifl.controls.ninja3v3.Ninja3v3ChallengeWindow";
      
      public static const NINJA_3V3_INVITE_WINDOW:String = "com.mxw.uifl.controls.ninja3v3.Ninja3v3InviteWindow";
      
      public static const NINJA_3V3_TEAM_INVITE_WINDOW:String = "com.mxw.uifl.controls.ninja3v3.Ninja3v3TeamInviteWindow";
      
      public static const NINJA_3V3_TEAM_DETAIL_WINDOW:String = "com.mxw.uifl.controls.ninja3v3.Ninja3v3TeamDetailWindow";
      
      public static const NINJA_3V3_CREATE_TEAM_WINDOW:String = "com.mxw.uifl.controls.ninja3v3.Ninja3v3CreateTeamWindow";
      
      public static const KUA_FU_HELP_WINDOW:String = "com.mxw.uifl.controls.kuafu.KuaFuHelpWindow";
      
      public static const KUA_FU_CASHSHOP_WINDOW:String = "com.mxw.uifl.controls.kuafu.KuaFuCashShopWindow";
      
      public static const GOUYU_CARRY_WINDOW:String = "com.mxw.uifl.controls.equip.GouYuCarryWindow";
      
      public static const KUAFU_CHANNEL_WINDOW:String = "com.mxw.uifl.controls.kuafu.KuaFuChannelWindow";
      
      public static const LEAVE_WORD_WINDOW:String = "com.mxw.uifl.controls.troop.LeaveWordWindow";
      
      public static const PROPOSAL_WINDOW:String = "com.mxw.uifl.controls.spousal.ProposalWindow";
      
      public static const PROPOSAL2_WINDOW:String = "com.mxw.uifl.controls.spousal.ProposalWindow";
      
      public static const WEDDING_WINDOW:String = "com.mxw.uifl.controls.spousal.WeddingWindow";
      
      public static const DIVORCE_WINDOW:String = "com.mxw.uifl.controls.troop.DivorceWindow";
      
      public static const CHAR_OTHER_BAMEN_WINDOW:String = "com.mxw.uifl.controls.char.CharOtherJinmaiWindow";
      
      public static const UPDATE_HUNJIE_WINDOW:String = "com.mxw.uifl.controls.troop.UpdateHunjieWindow";
      
      public static const YELLOWEQUIP_LIANZHI_WINDOW:String = "com.mxw.uifl.controls.equip.YellowEquipLianZhiWindow";
      
      public static const KUAFU_JINGJI_RESULT_WINDOW:String = "com.mxw.uifl.controls.kuafu.KuaFuJingJiResultWindow";
      
      public static const PRIZEBOX_PROP_WINDOW:String = "com.mxw.uifl.controls.copy.PrizeBoxPropWindow";
      
      public static const KUAFU_JINGJI_INFO_WINDOW:String = "com.mxw.uifl.controls.kuafu.KuaFuJingJiInfoWindow";
      
      public static const KUAFU_JINGJI_SURE_WINDOW:String = "com.mxw.uifl.controls.kuafu.KuaFuJingJiSureWindow";
      
      public static const KUAFU_FLAG_SCORE_WINDOW:String = "com.mxw.uifl.controls.kuafu.KuaFuFlagScoreWindow";
      
      public static const WAISAI_TUIJIAN_WINDOW:String = "com.mxw.uifl.controls.component.WaiSaiTuiJianWindow";
      
      public static const ACCEPTPRENTECE_OR_TEACHER_WINDOW:String = "com.mxw.uifl.controls.mentoring.AcceptPrenticeOrTeacherWindow";
      
      public static const COMMEND_TEACHER_OR_PRENTECE_WINDOW:String = "com.mxw.uifl.controls.mentoring.CommendTeacherOrPrentice";
      
      public static const AGREEST_TOTUR_WINDOW:String = "com.mxw.uifl.controls.mentoring.AgreestToturWindow";
      
      public static const TAKE_PRIAE_WINDOW:String = "com.mxw.uifl.controls.mentoring.TakePrizeWindow";
      
      public static const REPUTE_SHOP_WINDOW:String = "com.mxw.uifl.controls.mentoring.ReputeShopWindow";
      
      public static const MUVSXIAORESULTWINDOW:String = "com.mxw.uifl.controls.pvp.MuVsXiaoResultWindow";
      
      public static const PVP_WINDOW:String = "com.mxw.uifl.controls.pvp.PvpWindow";
      
      public static const PVP_RANK_WINDOW:String = "com.mxw.uifl.controls.pvp.PvpRankWindow";
      
      public static const PVP_RESULT_WINDOW:String = "com.mxw.uifl.controls.pvp.PvpResultWindow";
      
      public static const PVP_ZHANBAO_WINDOW:String = "com.mxw.uifl.controls.pvp.PvpZhanBaoWindow";
      
      public static const TWOPASSWORD_SAY_WINDOW:String = "com.mxw.uifl.controls.twoPassword.TwoPasswordSayWindow";
      
      public static const SETPASSWORD_PANE1:String = "com.mxw.uifl.controls.twoPassword.SetPasswordPane1";
      
      public static const SETPASSWORD_PANE2:String = "com.mxw.uifl.controls.twoPassword.SetPasswordPane2";
      
      public static const SETPASSWORD_PANE3:String = "com.mxw.uifl.controls.twoPassword.SetPasswordPane3";
      
      public static const UNCHAIN_LOOK_WINDOW:String = "com.mxw.uifl.controls.twoPassword.UnchainLookWindow";
      
      public static const UPDATEPASSWORD_WINDOW:String = "com.mxw.uifl.controls.twoPassword.UpdatePasswordWindow";
      
      public static const KUNCHONG_STRENGTH_WINDOW:String = "com.mxw.uifl.controls.kunChong.KunChongStrengthWindow";
      
      public static const KUNCHONG_INTRODUCE_WINDOW:String = "com.mxw.uifl.controls.kunChong.KunChongIntroduceWindow";
      
      public static const ZHONGREN_RESULT_WINDOW:String = "com.mxw.uifl.controls.kuafu.ZhongRenResultWindow";
      
      public static const ZHONGREN_RULE_WINDOW:String = "com.mxw.uifl.controls.kuafu.ZhongRenRuleWindow";
      
      public static const ZHONGREN_TIME_RULE_WINDOW:String = "com.mxw.uifl.controls.kuafu.ZhongRenTimeRuleWindow";
      
      public static const ZHONGREN_ZHU_WEI_WINDOW:String = "com.mxw.uifl.controls.kuafu.ZhongRenZhuWeiWindow";
      
      public static const ZHONGREN_DESCRIPTION_WINDOW:String = "com.mxw.uifl.controls.kuafu.ZhongRenDescriptionWindow";
      
      public static const ZHONGREN_JOIN_WINDOW:String = "com.mxw.uifl.controls.kuafu.ZhongRenJoinWindow";
      
      public static const SELLGOLDPANE:String = "com.mxw.uifl.controls.cashShop.SellGoldPane";
      
      public static const LINGHUA_WINDOW:String = "com.mxw.uifl.controls.lingQi.LingHuaWindow";
      
      public static const XILIAN_WINDOW:String = "com.mxw.uifl.controls.lingQi.XiLianWindow";
      
      public static const KAIGUANG_WINDOW:String = "com.mxw.uifl.controls.lingQi.KaiGuangWindow";
      
      public static const DUIHUAN_WINDOW:String = "com.mxw.uifl.controls.lingQi.DuiHuanWindow";
      
      public static const RENJU_KAIGUANG_WINDOW:String = "com.mxw.uifl.controls.renJu.RenJuKaiGuangWindow";
      
      public static const RENJU_DUIHUAN_WINDOW:String = "com.mxw.uifl.controls.renJu.RenJuDuiHuanWindow";
      
      public static const EQUIPJINJIE_WINDOW:String = "com.mxw.uifl.controls.equip.EquipJinJieWindow";
      
      public static const EQUIP_CONVERT_WINDOW:String = "com.mxw.uifl.controls.equip.EquipConvertWindow";
      
      public static const FAMILLY_BOSSPRIZETIP_WINDOW:String = "com.mxw.uifl.controls.familly.FamillyBossPrizeTip";
      
      public static const OLDPLAYER_ACTIVITY_WINDOW:String = "com.mxw.uifl.controls.activityoldplayer.OldPlayerActivityWindow";
      
      public static const GUOQING_LIBAO_WINDOW:String = "com.mxw.uifl.controls.activitytmp.GuoQingLiBaoWindow";
      
      public static const MUYE_BATTLE_ZHANCHANG_WINDOW:String = "com.mxw.uifl.controls.muyedazhan.ZhanChangWindow";
      
      public static const MUYE_BATTLE_ZHANDOU_WINDOW:String = "com.mxw.uifl.controls.muyedazhan.ZhanDouInfoWindow";
      
      public static const MUYE_BATTLE_RESULT_WINDOW:String = "com.mxw.uifl.controls.muyedazhan.ZhanDouResultWindow";
      
      public static const MUYE_BATTLE_RULE_WINDOW:String = "com.mxw.uifl.controls.muyedazhan.MuYeZhanRuleWindow";
      
      public static const MARRY_CANJIA_WINDOW:String = "com.mxw.uifl.controls.marry.MarryCanJiaWindow";
      
      public static const MARRY_HONGBAO_WINDOW:String = "com.mxw.uifl.controls.marry.MarryHongBaoWindow";
      
      public static const MARRY_JUBAN_WINDOW:String = "com.mxw.uifl.controls.marry.MarryJuBanWindow";
      
      public static const REFRESH_DAILY_QUEST_WINDOW:String = "com.mxw.uifl.controls.component.RefreshDailyQuestWindow";
      
      public static const HUSONGQUEST_WINDOW:String = "com.mxw.uifl.controls.husong.HuSongQuestWindow";
      
      public static const MARRY_ZENGHUA_WINDOW:String = "com.mxw.uifl.controls.marry.MarryZengHuaWindow";
      
      public static const HUSONGNOTICE_WINDOW:String = "com.mxw.uifl.controls.husong.HuSongNoticeWindow";
      
      public static const MY_FLOWER_WINDOW:String = "com.mxw.uifl.controls.marry.MyFlowerWindow";
      
      public static const FAMILLY_QUEST_WINDOW:String = "com.mxw.uifl.controls.famillyquest.FamillyQuestWindow";
      
      public static const JUEDOU_WINDOW:String = "com.mxw.uifl.controls.juedou.JueDouWindow";
      
      public static const CHUNJIEHUODONG_WINDOW:String = "com.mxw.uifl.controls.huodong.chunjiehuodong.ChunJieHuoDongWindow";
      
      public static const KUAFUCHARGE_WINDOW:String = "com.mxw.uifl.controls.huodong.kuafuchongzhi.KuaFuChargeWindow";
      
      public static const MYSTERY_WINDOW:String = "com.mxw.uifl.controls.mystery.MysteryWindow";
      
      public static const FAMILLY_SHOP_WINDOW:String = "com.mxw.uifl.controls.famillyshop.FamillyShopWindow";
      
      public static const FACEBOOK_CHARGE_WINDOW:String = "com.mxw.uifl.controls.vip.FaceBookChargeWindow";
      
      public static const BORDER_GAP:Number = 5;
      
      public static const CONTENT_GAP:Number = 8;
      
      public static const BUTTON_GAP:Number = 4;
      
      public static const TEXT_GAP:Number = 2;
      
      public static const REEL_IDENTIFY:String = "identify";
      
      public static const REEL_UNIDENTIFY:String = "unidentify";
      
      public static const REEL_UNINLAY:String = "uninlay";
      
      public static const REEL_STRENGTH:String = "strength";
      
      public static const COMMON_TEXT_COLOR:uint = 16750400;
      
      public static const TROOP_MAX_NUM:int = 6;
      
      public static const ZQ_MAX:int = 20000000;
      
      public static var isShowKuaiSuShengJieMenu:Boolean = true;
      
      public static var isEnableDrag:Boolean = true;
      
      public static var isActivityItemData:Boolean = false;
      
      public static var _isDataItemWindow:Boolean = false;
      
      public static var _isDataEquipWindow:Boolean = false;
      
      public static var isUseBossJuanzhou:Boolean = false;
      
      public static var UI_WHITE:uint = 16777215;
      
      public static var UI_BLUE:uint = 2003199;
      
      public static var UI_ORANGE:uint = 16748800;
      
      public static var UI_GREEN:uint = 65280;
      
      public static var UI_YELLOW:uint = 16773120;
      
      public static var UI_PINK:uint = 16733336;
      
      public static var UI_ZHONG_SE:uint = 16565145;
      
      public static var UI_ZHI_SE:uint = 12190201;
      
      public static var UI_RED:uint = 16711680;
      
      public static var UI_HUI_SE:uint = 8947848;
      
      public static var UI_QIAN_ZONG_SE:uint = 16775101;
      
      public static var storageTabBtnName:Array = [LangUtil.get("ONE"),LangUtil.get("TWO"),LangUtil.get("THREE"),LangUtil.get("FOUR"),LangUtil.get("FIVE"),LangUtil.get("SIX"),LangUtil.get("SEVEN"),LangUtil.get("EIGHT"),LangUtil.get("NINE")];
      
      public static const fenYeSelection:Array = [{
         "label":LangUtil.get("PAGE_TEN"),
         "data":10
      },{
         "label":LangUtil.get("PAGE_THIRTY"),
         "data":30
      },{
         "label":LangUtil.get("PAGE_FIFTY"),
         "data":50
      },{
         "label":LangUtil.get("PAGE_HUNDRED"),
         "data":100
      }];
      
      public static const btn_width_one:int = 25;
      
      public static const btn_width_two:int = 37;
      
      public static const btn_width_three:int = 49;
      
      public static const btn_width_four:int = 61;
      
      public static const btn_width_five:int = 70;
      
      public static const btn_width_six:int = 82;
      
      public static const btn_width_seven:int = 94;
      
      public static const xingYunJingRatio:Number = 3;
      
      public static const SKILL_MAX_POINTS:int = 5400;
      
      public static const JIN_MAI_MAX_POINTS:int = 181;
      
      public static const CHENG_JIU_MAX_POINTS:int = 503;
      
      public static var bailianEnterInfoList:Array = [];
      
      public static var userCfg:Object = {
         "bamen":{
            "useTongRen":false,
            "count":0
         },
         "eqipApt":{
            "useXingYunFu":false,
            "count":0
         },
         "equipJie":{
            "useXingYunFu":false,
            "count":0
         },
         "canJuan":{
            "useXingYunFu":false,
            "count":0
         },
         "petJie":{"useJiYiFu":false},
         "petAttack":{
            "useXingYunFu":false,
            "count":0
         },
         "petDefend":{
            "useXingYunFu":false,
            "count":0
         },
         "petLinQiao":{
            "useXingYunFu":false,
            "count":0
         },
         "petjianTi":{
            "useXingYunFu":false,
            "count":0
         },
         "riHuan":{
            "auto":false,
            "stop":false
         }
      };
      
      public function UIConfig()
      {
         super();
      }
      
      public static function getLianXuArrByNum(param1:int) : Array
      {
         var _loc2_:Array = new Array();
         var _loc3_:int = 1;
         while(_loc3_ <= param1)
         {
            _loc2_.push(_loc3_);
            _loc3_++;
         }
         return _loc2_;
      }
   }
}

