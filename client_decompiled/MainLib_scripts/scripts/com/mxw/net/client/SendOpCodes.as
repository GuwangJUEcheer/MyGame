package com.mxw.net.client
{
   public class SendOpCodes
   {
      
      public static const HELLO:int = 1;
      
      public static const LOGIN_PASSWORD:int = 6;
      
      public static const PONG:int = 19;
      
      public static const SERVERSTATUS_REQUEST:int = 5;
      
      public static const CHARLIST_REQUEST:int = 9;
      
      public static const CHAR_SELECT:int = 10;
      
      public static const CREATE_CHAR:int = 17;
      
      public static const SET_GENDER:int = 4;
      
      public static const ACTIVATE_QUERY:int = 18;
      
      public static const PLAYER_LOGGEDIN:int = 11;
      
      public static const MOVE_PLAYER:int = 36;
      
      public static const MOB_ATTACK:int = 39;
      
      public static const CLOSE_RANGE_ATTACK:int = 40;
      
      public static const RANGED_ATTACK:int = 41;
      
      public static const MOVE_LIFE:int = 183;
      
      public static const MOB_DAMAGE_MOB:int = 189;
      
      public static const MAGIC_ATTACK:int = 42;
      
      public static const CHANGE_MAP:int = 33;
      
      public static const CHANGE_KEYMAP:int = 131;
      
      public static const SPECIAL_MOVE:int = 88;
      
      public static const SUMMON_ATTACK:int = 174;
      
      public static const MOVE_SUMMON:int = 173;
      
      public static const NPC_TALK:int = 54;
      
      public static const NPC_TALK_MORE:int = 56;
      
      public static const NPC_TALK_MORE_EX:int = 57;
      
      public static const NPC_ACTION:int = 192;
      
      public static const QUEST_ACTION:int = 104;
      
      public static const GENERAL_CHAT:int = 45;
      
      public static const ITEM_MOVE:int = 68;
      
      public static const ITEM_PICKUP:int = 198;
      
      public static const USE_ITEM:int = 69;
      
      public static const QUEST_INFO:int = 443;
      
      public static const WHISPER:int = 117;
      
      public static const TAKE_DAMAGE:int = 44;
      
      public static const PLAYER_UPDATE:int = 224;
      
      public static const NPC_SHOP:int = 58;
      
      public static const STORAGE:int = 59;
      
      public static const REWASH_AP:int = 83;
      
      public static const DISTRIBUTE_AP:int = 84;
      
      public static const DISTRIBUTE_AUTO_AP:int = 85;
      
      public static const DISTRIBUTE_SP:int = 87;
      
      public static const PET_ACTION:int = 95;
      
      public static const PET_CHAT:int = 166;
      
      public static const PET_COMMAND:int = 167;
      
      public static const PET_AUTO_POT:int = 144;
      
      public static const PET_LOOT:int = 168;
      
      public static const MOVE_PET:int = 165;
      
      public static const PET_FOOD:int = 73;
      
      public static const PARTY_OPERATION:int = 120;
      
      public static const PLAYER_INTERACTION:int = 119;
      
      public static const BUDDYLIST_MODIFY:int = 126;
      
      public static const USE_CASH_ITEM:int = 76;
      
      public static const TOUCH_REACTOR:int = 202;
      
      public static const DAMAGE_REACTOR:int = 201;
      
      public static const MESO_DROP:int = 91;
      
      public static const GUILD_OPERATION:int = 122;
      
      public static const DENY_GUILD_REQUEST:int = 123;
      
      public static const CHANGE_CHANNEL:int = 34;
      
      public static const MESSENGER:int = 118;
      
      public static const CHAR_INFO_REQUEST:int = 94;
      
      public static const GIVE_FAME:int = 92;
      
      public static const MULTI_CHAT:int = 116;
      
      public static const SKILL_EFFECT:int = 90;
      
      public static const MONSTER_CARNIVAL:int = 272;
      
      public static const COPY_ACTION:int = 819;
      
      public static const XIULIAN_ACTION:int = 820;
      
      public static const MOVETO_NPCMAP:int = 4027;
      
      public static const VISITED_MAPS:int = 1024;
      
      public static const DELETE_CHAR:int = 1025;
      
      public static const GENERATE_CHAR_NAME:int = 1028;
      
      public static const ITEM_CHANGE:int = 1040;
      
      public static const HEAL_OVER_TIME:int = 86;
      
      public static const FEED_BACK:int = 1056;
      
      public static const SHOW_CASH_SHOP:int = 1072;
      
      public static const CS_REQ_MONEY:int = 431;
      
      public static const CS_REQ_CATEGORY:int = 432;
      
      public static const CS_SEARCH:int = 1075;
      
      public static const CS_REQ_HOT:int = 1076;
      
      public static const CS_REQ_SHOPPING:int = 1081;
      
      public static const CS_REQ_CATEGORY_EXTEND:int = 1084;
      
      public static const CS_REQ_STORAGE_EXTEND:int = 1085;
      
      public static const CS_REQ_CASH_ITEM_INFO:int = 1086;
      
      public static const EVENT_ACTION:int = 1104;
      
      public static const CHANNEL_CHAT:int = 1280;
      
      public static const MAKE_ALIVE:int = 1281;
      
      public static const CHAR_SEARCH:int = 1282;
      
      public static const CHAR_CONFIG:int = 1283;
      
      public static const BIGUAN:int = 1284;
      
      public static const USER_BALANCE:int = 1285;
      
      public static const FUDAI:int = 1286;
      
      public static const MAI:int = 1287;
      
      public static const ITEM_SORT:int = 66;
      
      public static const STALL_ACTION:int = 1296;
      
      public static const PET_ATTACK:int = 1312;
      
      public static const COUPLE_ATTACK:int = 1313;
      
      public static const PLAYER_ATTACK:int = 1328;
      
      public static const PLAYER_DAMAGE:int = 1329;
      
      public static const SKILL_CHANGE:int = 1330;
      
      public static const PET_DAMAGE:int = 1331;
      
      public static const ITEM_SPLIT:int = 1332;
      
      public static const GIFT:int = 1344;
      
      public static const CHENG_JIU:int = 1345;
      
      public static const PAI_HANG:int = 1346;
      
      public static const PORTAL_PANEL:int = 1349;
      
      public static const WANG_LIST:int = 1351;
      
      public static const CAN_JUAN_ACTION:int = 1352;
      
      public static const HUO_DONG_PANEL:int = 1353;
      
      public static const STOP_AGGRO:int = 1376;
      
      public static const CARD_ACTION:int = 1392;
      
      public static const CHAT_MESSAGE:int = 1536;
      
      public static const BANGHUI:int = 1552;
      
      public static const ITEM_MISC:int = 1568;
      
      public static const CHEAT_REPORT:int = 1569;
      
      public static const PVE_ACTION:int = 1572;
      
      public static const OPEN_PVP_ACTION:int = 1792;
      
      public static const HANG_ACTION:int = 1808;
      
      public static const HUODONG_ACTION:int = 1809;
      
      public static const FRIENDLIST:int = 127;
      
      public static const TUTOR:int = 77;
      
      public static const MOB_SKILL:int = 1812;
      
      public static const PLAYER_PARAMS:int = 1813;
      
      public static const CZHUODONG:int = 1814;
      
      public static const MAP_FLAG_ACTION:int = 1815;
      
      public static const XIUXING:int = 1816;
      
      public static const AN_QI:int = 1817;
      
      public static const VIP:int = 1818;
      
      public static const EXCHANGE_ACTION:int = 1820;
      
      public static const XIELUNYAN_ACTION:int = 1821;
      
      public static const BUFF_HECHENG:int = 1822;
      
      public static const SPIRIT_ACTION:int = 1823;
      
      public static const WAR_BAG_ACTION:int = 1824;
      
      public static const WAR_PANEL_ACTION:int = 1825;
      
      public static const BAO_XIANG_ACTION:int = 1826;
      
      public static const CANCEL_HIDE:int = 1827;
      
      public static const HERO_ACTION:int = 1828;
      
      public static const HOKAGE_COLLECTION:int = 2342;
      
      public static const WAR_3V3_PANEL_ACTION:int = 1840;
      
      public static const WAR_3V3_FLAG_OCCUPATION:int = 1841;
      
      public static const WAR_3V3_LEAVE:int = 1845;
      
      public static const SWORD_ACTION:int = 2080;
      
      public static const LING:int = 2081;
      
      public static const RENJU:int = 2082;
      
      public static const MUYE_VS_XIAO:int = 2305;
      
      public static const PK_ACTION:int = 2306;
      
      public static const ROU_QUAN:int = 2307;
      
      public static const COOPERATOR:int = 2308;
      
      public static const SECOND_LEVEL_PASSWORD:int = 2309;
      
      public static const WAR_WORLDCUP:int = 2312;
      
      public static const LUN_HUI_YAN:int = 2313;
      
      public static const MONEY_SELL:int = 2315;
      
      public static const JIE_YIN:int = 2318;
      
      public static const FLY_NOTICE:int = 2320;
      
      public static const RETURN_ACTIVITY:int = 2321;
      
      public static const ZHONGQIU_HUODONG:int = 2322;
      
      public static const MUYE_BATTLE:int = 2323;
      
      public static const STONE_MERGE:int = 2324;
      
      public static const MIXIN:int = 2325;
      
      public static const HUO_YUE:int = 2326;
      
      public static const LOCAL_PK_ACTION:int = 2327;
      
      public static const CHUNJIE_HUODONG:int = 2328;
      
      public static const GLOBLE_PAIHANG:int = 2329;
      
      public static const CHANGE_NAMES:int = 2330;
      
      public static const WORLD_BOSS:int = 2341;
      
      public static const TOWER_ACTION:int = 1830;
      
      public static const NINJA_3V3_ACTION:int = 2343;
      
      public static const BOUNTY_ACTION:int = 2344;
      
      public static const AUCTION_ACTION:int = 6667;
      
      public static const EDO_TENSEI_CONTROL:int = 7778;
      
      public static const AUTO_SELL_CONFIG:int = 7779;
      
      public static const NEWS:int = 7780;
      
      public static const EFFECT_SWITCH:int = 7781;
      
      public function SendOpCodes()
      {
         super();
      }
   }
}

