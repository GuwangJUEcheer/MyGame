package com.mxw.common.gameCommon.language
{
   import com.mxw.common.tools.LangUtil;
   import com.mxw.data.skill.SkillJingJie;
   
   public class CN
   {
      
      public static const LIAN_ZHAN:String = "LianZhan";
      
      public static const PET_ICON_FIGHT:String = "PetIconFight";
      
      public static const PET_ICON_FU:String = "PetIconFu";
      
      public static const PET_EQPBROKENF:String = "EqpBrokenF";
      
      public static const TROOPCAPTAIN_ICON:String = "TroopCaptainIcon";
      
      public static const QUAN_ICON:String = "QuanIcon";
      
      public static const ICON_SALE:String = "IconSale";
      
      public static const ICON_HOT:String = "IconHot";
      
      public static const CHONG_ZHI_BUTTON_UPSKIN:String = "ChongZhiButtonUpSkin";
      
      public static const PET_TRADE_ICON:String = "PetTradeIcon";
      
      public static const BACK_UP_SKIN:String = "BackUpSkin";
      
      public static const PICK_UP_BUTTON_SKIN:String = "PickUpButtonSKin";
      
      public static const SELL_UP_SKIN:String = "SellUpSkin";
      
      public static const YUELIFU_UP_SKIN:String = "YueliFuUpSkin";
      
      public static const GIFT_CODEBTN_SKIN:String = "GiftCodeBtnSkin";
      
      public static const SIGNINBTN_SKIN:String = "SignInBtnSkin";
      
      public static const PRIZEBTN_UP_SKIN:String = "PrizeBtnUpSkin";
      
      public static const DAI_UP_SKIN:String = "DaiUpSkin";
      
      public static const CHANG_UP_SKIN:String = "ChangUpSkin";
      
      public static const XINFUBUTTON_SKIN:String = "XinFuButtonSKin";
      
      public static const MENU_BUTTON_SKIN:String = "MenuSkin";
      
      public static const GUAJIBTN2_SKIN:String = "GuaJiBtn2Skin";
      
      public static const PETBTN2_SKIN:String = "PetBtn2Skin";
      
      public static const PRACTISEBTN2_SKIN:String = "PractiseBtn2Skin";
      
      public static const BIGUANEXPBTN2_SKIN:String = "BiGuanExpBtn2Skin";
      
      public static const YIJIANXUEXI_SKIN:String = "YiJianXueXi";
      
      public static const ZHAN_SKIN:String = "ZhanButtonSkin";
      
      public function CN()
      {
         super();
      }
      
      public static function get SYSTEM_CONFIG_FORBID_WHISPER_TIP() : String
      {
         return LangUtil.get("SYSTEM_CONFIG_FORBID_WHISPER_TIP");
      }
      
      public static function get DETAILS_TIMES_ATK() : String
      {
         return LangUtil.get("DETAILS_TIMES_ATK");
      }
      
      public static function setTextColor(param1:String, param2:uint) : String
      {
         return "<font color=\"#" + param2.toString(16) + "\">" + param1 + "</font>";
      }
      
      public static function get TAKE_STORAGE_MONEY() : String
      {
         return LangUtil.get("TAKE_STORAGE_MONEY");
      }
      
      public static function get SUCCESS_WINDOW_TITLE() : String
      {
         return LangUtil.get("SUCCESS_WINDOW_TITLE");
      }
      
      public static function get WORLD_MAP_CURRENT_MAP() : String
      {
         return LangUtil.get("WORLD_MAP_CURRENT_MAP");
      }
      
      public static function get PERSONAL_SHOP_08_PERCENTAGE() : String
      {
         return LangUtil.get("PERSONAL_SHOP_08_PERCENTAGE");
      }
      
      public static function get PETWINDOW_XIEDAI() : String
      {
         return LangUtil.get("PETWINDOW_XIEDAI");
      }
      
      public static function get THROUGHALLMAI_WINDOW_SAY() : String
      {
         return LangUtil.get("THROUGHALLMAI_WINDOW_SAY");
      }
      
      public static function get FAMILLY_MANAGER_TUICHU_JIAZU() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_TUICHU_JIAZU");
      }
      
      public static function get COPY_JIANGLI() : String
      {
         return LangUtil.get("COPY_JIANGLI");
      }
      
      public static function get DISTIL_KE() : String
      {
         return LangUtil.get("DISTIL_KE");
      }
      
      public static function get EQUIPMENT_HAIR() : String
      {
         return LangUtil.get("EQUIPMENT_HAIR");
      }
      
      public static function get PRIZE_VIEW_DETAIL_WINDOW_LINGJIANG() : String
      {
         return LangUtil.get("PRIZE_VIEW_DETAIL_WINDOW_LINGJIANG");
      }
      
      public static function get WANG_BOSS_REFURBISH_MAP() : String
      {
         return LangUtil.get("WANG_BOSS_REFURBISH_MAP");
      }
      
      public static function get THROUGH_SHOULIJIAN_BUY_ITME() : String
      {
         return LangUtil.get("THROUGH_SHOULIJIAN_BUY_ITME");
      }
      
      public static function get KEYBOARD_SHORTCUT_KEY() : String
      {
         return LangUtil.get("KEYBOARD_SHORTCUT_KEY");
      }
      
      public static function get REFRESH_WINDOW_CHONGLIAN() : String
      {
         return LangUtil.get("REFRESH_WINDOW_CHONGLIAN");
      }
      
      public static function get PETLAYERTAB_JIN_JIE_SUCCESS_PROMPT() : String
      {
         return LangUtil.get("PETLAYERTAB_JIN_JIE_SUCCESS_PROMPT");
      }
      
      public static function get PERSONAL_SHOP_2500W_HEREINBEFORE_COIN() : String
      {
         return LangUtil.get("PERSONAL_SHOP_2500W_HEREINBEFORE_COIN");
      }
      
      public static function get STALL_LIST_WINDOW_TITLE() : String
      {
         return LangUtil.get("STALL_LIST_WINDOW_TITLE");
      }
      
      public static function get ENLARGE_WINDOW_DESC_STR1() : String
      {
         return LangUtil.get("ENLARGE_WINDOW_DESC_STR1");
      }
      
      public static function get DIALOG_BTN_NEXT() : String
      {
         return LangUtil.get("DIALOG_BTN_NEXT");
      }
      
      public static function get COMMON_SHAIKH() : String
      {
         return LangUtil.get("COMMON_SHAIKH");
      }
      
      public static function get CASH_SHOP_BAND_MONEY_TIP() : String
      {
         return LangUtil.get("CASH_SHOP_BAND_MONEY_TIP");
      }
      
      public static function get SLOT_FULL() : String
      {
         return LangUtil.get("SLOT_FULL");
      }
      
      public static function get CHARACTOR_TITLE_NAME() : String
      {
         return LangUtil.get("CHARACTOR_TITLE_NAME");
      }
      
      public static function get LINGQU_JIANGLI() : String
      {
         return LangUtil.get("WAISAI_TITLE");
      }
      
      public static function get ENLARGE_WINDOW_DESC_STR2() : String
      {
         return LangUtil.get("ENLARGE_WINDOW_DESC_STR2");
      }
      
      public static function get PET_TAB() : String
      {
         return LangUtil.get("PET_TAB");
      }
      
      public static function get PRIZE_ONLINE_DESC() : String
      {
         return LangUtil.get("PRIZE_ONLINE_DESC");
      }
      
      public static function get DETAILS_TIMES_AVD() : String
      {
         return LangUtil.get("DETAILS_TIMES_AVD");
      }
      
      public static function get CHATPANE_BTN_TIP_TEXT() : Array
      {
         return [CHATPANE_BTN_TIP_TEXT_1,CHATPANE_BTN_TIP_TEXT_2,CHATPANE_BTN_TIP_TEXT_3,CHATPANE_BTN_TIP_TEXT_4,CHATPANE_BTN_TIP_TEXT_5,CHATPANE_BTN_TIP_TEXT_6];
      }
      
      public static function get SEARCHPLAYER_WINDOW_YAOQING_JIARU() : String
      {
         return LangUtil.get("SEARCHPLAYER_WINDOW_YAOQING_JIARU");
      }
      
      public static function get ZENGHUA() : String
      {
         return LangUtil.get("ZENGHUA");
      }
      
      public static function get SUISHENPET_TITLE() : String
      {
         return LangUtil.get("SUISHENPET_TITLE");
      }
      
      public static function get SEARCH_RESULTS() : String
      {
         return LangUtil.get("SEARCH_RESULTS");
      }
      
      public static function get KEYBOARD_SHORTCUT_KEY_BAG() : String
      {
         return LangUtil.get("KEYBOARD_SHORTCUT_KEY_BAG");
      }
      
      public static function get NOTICE_TISHI_WINDOW_TITLE() : String
      {
         return LangUtil.get("NOTICE_TISHI_WINDOW_TITLE");
      }
      
      public static function get GOU_YU_RESET_NAME() : String
      {
         return LangUtil.get("GOU_YU_RESET_NAME");
      }
      
      public static function get PROM_BIND_MONEY_GET() : String
      {
         return LangUtil.get("PROM_BIND_MONEY_GET");
      }
      
      public static function get SKILL_TOOLTIP_PRACTISE() : String
      {
         return LangUtil.get("SKILL_TOOLTIP_PRACTISE");
      }
      
      public static function get BIGUAN_DANBEI_SHOUYI() : String
      {
         return LangUtil.get("BIGUAN_DANBEI_SHOUYI");
      }
      
      public static function get MENU_EXP_TIP() : String
      {
         return LangUtil.get("MENU_EXP_TIP");
      }
      
      public static function get PETWINDOW_MENG_HUAN_DU_TIP() : String
      {
         return LangUtil.get("PETWINDOW_MENG_HUAN_DU_TIP");
      }
      
      public static function get PETINFOWINDOW_JI() : String
      {
         return LangUtil.get("PETINFOWINDOW_JI");
      }
      
      public static function get LEVEL_BUNENG_SHIYONG() : String
      {
         return LangUtil.get("LEVEL_BUNENG_SHIYONG");
      }
      
      public static function get PETWINDOW_KONG_XIAN_SHOU_LAN() : String
      {
         return LangUtil.get("PETWINDOW_KONG_XIAN_SHOU_LAN");
      }
      
      public static function get JINGMAI_SOURCE_ZONGLAN() : String
      {
         return LangUtil.get("JINGMAI_SOURCE_ZONGLAN");
      }
      
      public static function get BAO_MAN() : String
      {
         return LangUtil.get("BAO_MAN");
      }
      
      public static function get REMITMAP_WINDOW_TITLE() : String
      {
         return LangUtil.get("REMITMAP_WINDOW_TITLE");
      }
      
      public static function get QUEST_TRACKER_ITME_RENDERER_ZHOUHUAN() : String
      {
         return LangUtil.get("QUEST_TRACKER_ITME_RENDERER_ZHOUHUAN");
      }
      
      public static function get GUWAN_SHOUJI_BAR() : String
      {
         return LangUtil.get("GUWAN_SHOUJI_BAR");
      }
      
      public static function get ITEM_INFO_WINDOW_MAX_THREE() : String
      {
         return LangUtil.get("ITEM_INFO_WINDOW_MAX_THREE");
      }
      
      public static function get CHENGMI_SYSTEM_MANAGER_CURRENT_ONLINE_TIME() : String
      {
         return LangUtil.get("CHENGMI_SYSTEM_MANAGER_CURRENT_ONLINE_TIME");
      }
      
      public static function get MENU_HECHENG() : String
      {
         return LangUtil.get("MENU_HECHENG");
      }
      
      public static function get PET_PROP_STRS() : Array
      {
         return [PET_PROP_STRS_1,PET_PROP_STRS_2,PET_PROP_STRS_3,PET_PROP_STRS_4,PET_PROP_STRS_5,PET_PROP_STRS_6,PET_PROP_STRS_7,PET_PROP_STRS_8];
      }
      
      public static function get KAITONG_BAMEN() : String
      {
         return LangUtil.get("KAITONG_BAMEN");
      }
      
      public static function get ZHOUHUAN_HORTATION_MAX() : String
      {
         return LangUtil.get("ZHOUHUAN_HORTATION_MAX");
      }
      
      public static function get GUWAN_SHOUJI_YIWAN_CHENG() : String
      {
         return LangUtil.get("GUWAN_SHOUJI_YIWAN_CHENG");
      }
      
      public static function get CASH_SHOP() : String
      {
         return LangUtil.get("CASH_SHOP");
      }
      
      public static function get SUCCESS_WINDOW_ZIDONG_LIJIANG() : String
      {
         return LangUtil.get("SUCCESS_WINDOW_ZIDONG_LIJIANG");
      }
      
      public static function get STOP_BTN() : String
      {
         return LangUtil.get("STOP_BTN");
      }
      
      public static function get STORAGE_WINDOW_TITLE() : String
      {
         return LangUtil.get("STORAGE_WINDOW_TITLE");
      }
      
      public static function get PETWINDOW_PRICE_DESC() : String
      {
         return LangUtil.get("PETWINDOW_PRICE_DESC");
      }
      
      public static function get PLAYER_SHOP_EVERY() : String
      {
         return LangUtil.get("PLAYER_SHOP_EVERY");
      }
      
      public static function get ITMEWINDOW_STALLLIST() : String
      {
         return LangUtil.get("ITMEWINDOW_STALLLIST");
      }
      
      public static function get EQUIP_STONE_COMPOSITE_DESCS_1() : String
      {
         return LangUtil.get("EQUIP_STONE_COMPOSITE_DESCS_1");
      }
      
      public static function get EQUIP_STONE_COMPOSITE_DESCS_2() : String
      {
         return LangUtil.get("EQUIP_STONE_COMPOSITE_DESCS_2");
      }
      
      public static function get EQUIP_STONE_COMPOSITE_DESCS_3() : String
      {
         return LangUtil.get("EQUIP_STONE_COMPOSITE_DESCS_3");
      }
      
      public static function get FAMILLY_FLAG_WINDOW_HELP() : String
      {
         return LangUtil.get("FAMILLY_FLAG_WINDOW_HELP");
      }
      
      public static function get STALL_LIST_WINDOW_INPUT_KEY() : String
      {
         return LangUtil.get("STALL_LIST_WINDOW_INPUT_KEY");
      }
      
      public static function get JINGMAI_SOURCE_SHENG_MEN() : String
      {
         return LangUtil.get("JINGMAI_SOURCE_SHENG_MEN");
      }
      
      public static function get FAMILLY_MANAGER_TANHE_ZUZHANG() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_TANHE_ZUZHANG");
      }
      
      public static function get PETSTUDYWINDOW_XUNYANG_TAB() : String
      {
         return LangUtil.get("PETSTUDYWINDOW_XUNYANG_TAB");
      }
      
      public static function get PETWINDOW_HUISHOU_BTN_NAME() : String
      {
         return LangUtil.get("PETWINDOW_HUISHOU_BTN_NAME");
      }
      
      public static function get BIGUAN_LINGFU_CELL_SOR_SOURCE_PRICE() : String
      {
         return LangUtil.get("BIGUAN_LINGFU_CELL_SOR_SOURCE_PRICE");
      }
      
      public static function get COMMON_XIAN() : String
      {
         return LangUtil.get("COMMON_XIAN");
      }
      
      public static function get POTONG_XIULI() : String
      {
         return LangUtil.get("POTONG_XIULI");
      }
      
      public static function get PETWINDOW_JIANSHENQIANLI_TIP() : String
      {
         return LangUtil.get("PETWINDOW_JIANSHENQIANLI_TIP");
      }
      
      public static function get MAIL_EXAMINE() : String
      {
         return LangUtil.get("MAIL_EXAMINE");
      }
      
      public static function get JIZU() : String
      {
         return LangUtil.get("JIZU");
      }
      
      public static function get CHAR_SECOND_ATTR_ATTACK_SPEED() : String
      {
         return LangUtil.get("CHAR_SECOND_ATTR_ATTACK_SPEED");
      }
      
      public static function get SELECT_TANWEI() : String
      {
         return LangUtil.get("SELECT_TANWEI");
      }
      
      public static function get RANK_BI_SHI_COUNT() : String
      {
         return LangUtil.get("RANK_BI_SHI_COUNT");
      }
      
      public static function get ENLARGE_WANT_COUNT_2() : String
      {
         return LangUtil.get("ENLARGE_WANT_COUNT_2");
      }
      
      public static function get FAMILLY_MANAGER_NI_MEIYOU_JIAZU() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_NI_MEIYOU_JIAZU");
      }
      
      public static function get QUEST() : String
      {
         return LangUtil.get("QUEST");
      }
      
      public static function get CHAR_JOB_DESC() : String
      {
         return LangUtil.get("CHAR_JOB_DESC");
      }
      
      public static function get FOUND_ROAD_LIST_TITLEC_OORDINATE() : String
      {
         return LangUtil.get("FOUND_ROAD_LIST_TITLEC_OORDINATE");
      }
      
      public static function get EFFOR_WINDOW_POINT_COUNT() : String
      {
         return LangUtil.get("EFFOR_WINDOW_POINT_COUNT");
      }
      
      public static function get YU_LIAN_GOU_YU_COMPOSITE_DESCS() : Array
      {
         return [YU_LIAN_GOU_YU_COMPOSITE_DESCS_1,YU_LIAN_GOU_YU_COMPOSITE_DESCS_2,YU_LIAN_GOU_YU_COMPOSITE_DESCS_3];
      }
      
      public static function get FAMILLY_MEMBERS_KAICHU_CHUZU() : String
      {
         return LangUtil.get("FAMILLY_MEMBERS_KAICHU_CHUZU");
      }
      
      public static function get PEISKILLITEMRENDERER_XUAN_ZHE() : String
      {
         return LangUtil.get("PEISKILLITEMRENDERER_XUAN_ZHE");
      }
      
      public static function get MTOOTIP_MANXING() : String
      {
         return LangUtil.get("MTOOTIP_MANXING");
      }
      
      public static function get FRIEND_MOVE() : String
      {
         return LangUtil.get("FRIEND_MOVE");
      }
      
      public static function get CHANNEL_CHANGE_TIP_SELECT() : String
      {
         return LangUtil.get("CHANNEL_CHANGE_TIP_SELECT");
      }
      
      public static function get PETWINDOW_LEVEL() : String
      {
         return LangUtil.get("PETWINDOW_LEVEL");
      }
      
      public static function get FRIEND_CHAT_MANAGER_ONFRIEND() : String
      {
         return LangUtil.get("FRIEND_CHAT_MANAGER_ONFRIEND");
      }
      
      public static function get EQUIPMENT_STRENGTH_LEVEL() : String
      {
         return LangUtil.get("EQUIPMENT_STRENGTH_LEVEL");
      }
      
      public static function get FAMILLY_MANAGER_ALL_MAP_SHENGXIAO() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_ALL_MAP_SHENGXIAO");
      }
      
      public static function get TRADK_YUANBAO_TITLE() : String
      {
         return LangUtil.get("TRADK_YUANBAO_TITLE");
      }
      
      public static function get SALE_LABEL() : String
      {
         return LangUtil.get("SALE_LABEL");
      }
      
      public static function get THROUGHALLMAI_WINDOW_BAMEN_SHENFU() : String
      {
         return LangUtil.get("THROUGHALLMAI_WINDOW_BAMEN_SHENFU");
      }
      
      public static function get COMMON_COLLAPSED() : String
      {
         return LangUtil.get("COMMON_COLLAPSED");
      }
      
      public static function get YU_LIAN_JIN_JIE_NAME() : String
      {
         return LangUtil.get("YU_LIAN_JIN_JIE_NAME");
      }
      
      public static function get THROUGH_SHOULIJIAN_KAISHI_TUPOPINGJING() : String
      {
         return LangUtil.get("THROUGH_SHOULIJIAN_KAISHI_TUPOPINGJING");
      }
      
      public static function get WORLD_MAP_TITLE() : String
      {
         return LangUtil.get("WORLD_MAP_TITLE");
      }
      
      public static function get SKILL_UPGRADE_REQ_COIN() : String
      {
         return LangUtil.get("SKILL_UPGRADE_REQ_COIN");
      }
      
      public static function get PETWINDOW_KUO_ZHAN_SHOU_LAN() : String
      {
         return LangUtil.get("PETWINDOW_KUO_ZHAN_SHOU_LAN");
      }
      
      public static function get FAMILLY_MEMBERS_BENZHOU_BOSS() : String
      {
         return LangUtil.get("FAMILLY_MEMBERS_BENZHOU_BOSS");
      }
      
      public static function get KEYBOARD_SHORTCUT_KEY_SYSTEM_CONFIG() : String
      {
         return LangUtil.get("KEYBOARD_SHORTCUT_KEY_SYSTEM_CONFIG");
      }
      
      public static function get CHAR_FIRST_ATTR_STRENGTH() : String
      {
         return LangUtil.get("CHAR_FIRST_ATTR_STRENGTH");
      }
      
      public static function get SAVE_AND_TAKE_BATCH_SAY() : String
      {
         return LangUtil.get("SAVE_AND_TAKE_BATCH_SAY");
      }
      
      public static function get PUTONG() : String
      {
         return LangUtil.get("PUTONG");
      }
      
      public static function get MTOOTIP_TIANSHENG() : String
      {
         return LangUtil.get("MTOOTIP_TIANSHENG");
      }
      
      public static function get KEYBOARD_SHORTCUT_KEY_HIDE_CHAR_PIC() : String
      {
         return LangUtil.get("KEYBOARD_SHORTCUT_KEY_HIDE_CHAR_PIC");
      }
      
      public static function get DEFFOR_DESINATION_PER_PAGE() : String
      {
         return LangUtil.get("DEFFOR_DESINATION_PER_PAGE");
      }
      
      public static function get COMMON_HIGH_COMMISSIONER() : String
      {
         return LangUtil.get("COMMON_HIGH_COMMISSIONER");
      }
      
      public static function get PERSONAL_SHOP_CHU_SHOU_ZHE_HUO_DE_JIN_E() : String
      {
         return LangUtil.get("PERSONAL_SHOP_CHU_SHOU_ZHE_HUO_DE_JIN_E");
      }
      
      public static function get SKILL_STUDY_ZU_GONG() : String
      {
         return LangUtil.get("SKILL_STUDY_ZU_GONG");
      }
      
      public static function get PETLAYERTAB_JIN_JIE_ZHU_FU() : String
      {
         return LangUtil.get("PETLAYERTAB_JIN_JIE_ZHU_FU");
      }
      
      public static function get RANK_PET_PHY() : String
      {
         return LangUtil.get("RANK_PET_PHY");
      }
      
      public static function get CUE_GRID_TYPE_QIUHUN_SHENQING() : String
      {
         return LangUtil.get("CUE_GRID_TYPE_QIUHUN_SHENQING");
      }
      
      public static function get GUAJI_AUTO_BATTLE_RANGE_LABEL() : String
      {
         return LangUtil.get("GUAJI_AUTO_BATTLE_RANGE_LABEL");
      }
      
      public static function get HANDIN_NPC_QUEST() : String
      {
         return LangUtil.get("HANDIN_NPC_QUEST");
      }
      
      public static function get SYSTEM_CONFIG_HIDE_XIN_TIAO() : String
      {
         return LangUtil.get("SYSTEM_CONFIG_HIDE_XIN_TIAO");
      }
      
      public static function get CHAR_SECOND_ATTR_DEFENCE_TIP() : String
      {
         return LangUtil.get("CHAR_SECOND_ATTR_DEFENCE_TIP");
      }
      
      public static function get EQUIPMENT_INCEVA() : String
      {
         return LangUtil.get("EQUIPMENT_INCEVA");
      }
      
      public static function get GUAJI_STOP_LABEL() : String
      {
         return LangUtil.get("GUAJI_STOP_LABEL");
      }
      
      public static function get COPY_EXIT_BTN() : String
      {
         return LangUtil.get("COPY_EXIT_BTN");
      }
      
      public static function get REWARD_TITLE() : String
      {
         return LangUtil.get("REWARD_TITLE");
      }
      
      public static function get QUEST_DIFFICULTY_DOWN() : String
      {
         return LangUtil.get("QUEST_DIFFICULTY_DOWN");
      }
      
      public static function get ZONGHE() : String
      {
         return LangUtil.get("ZONGHE");
      }
      
      public static function get GUAJI_AUTO_REPLY_HP_LABEL() : String
      {
         return LangUtil.get("GUAJI_AUTO_REPLY_HP_LABEL");
      }
      
      public static function get REMITCOPY_WINDOW_TITLE() : String
      {
         return LangUtil.get("REMITCOPY_WINDOW_TITLE");
      }
      
      public static function get FRIEND_TIP_CHAR_IS_FRIEND_ALREADY() : String
      {
         return LangUtil.get("FRIEND_TIP_CHAR_IS_FRIEND_ALREADY");
      }
      
      public static function get QUEST_DIALOG_YUHUAN() : String
      {
         return LangUtil.get("QUEST_DIALOG_YUHUAN");
      }
      
      public static function get CHAR_FIRST_ATTR_STRENGTH_TIP() : String
      {
         return LangUtil.get("CHAR_FIRST_ATTR_STRENGTH_TIP");
      }
      
      public static function get PETSKILLRESETWINDOW_RESET_SKILL_STR_2() : String
      {
         return LangUtil.get("PETSKILLRESETWINDOW_RESET_SKILL_STR_2");
      }
      
      public static function get CHAT_INFO() : String
      {
         return LangUtil.get("CHAT_INFO");
      }
      
      public static function get PLAYER_NAME() : String
      {
         return LangUtil.get("PLAYER_NAME");
      }
      
      public static function get STALL_WINDOW_NOTICE_1() : String
      {
         return LangUtil.get("STALL_WINDOW_NOTICE_1");
      }
      
      public static function get STALL_WINDOW_NOTICE_2() : String
      {
         return LangUtil.get("STALL_WINDOW_NOTICE_2");
      }
      
      public static function get STALL_WINDOW_NOTICE_3() : String
      {
         return LangUtil.get("STALL_WINDOW_NOTICE_3");
      }
      
      public static function get GAME_LOADING_MAP_DATA() : String
      {
         return LangUtil.get("GAME_LOADING_MAP_DATA");
      }
      
      public static function get STALL_WINDOW_NOTICE_5() : String
      {
         return LangUtil.get("STALL_WINDOW_NOTICE_5");
      }
      
      public static function get STALL_WINDOW_NOTICE_6() : String
      {
         return LangUtil.get("STALL_WINDOW_NOTICE_6");
      }
      
      public static function get STALL_WINDOW_NOTICE_7() : String
      {
         return LangUtil.get("STALL_WINDOW_NOTICE_7");
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_10_1() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_10_1");
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_10_2() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_10_2");
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_10_3() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_10_3");
      }
      
      public static function get STALL_WINDOW_NOTICE_4() : String
      {
         return LangUtil.get("STALL_WINDOW_NOTICE_4");
      }
      
      public static function get LINGQU_SHOUYI_ZHENQI() : String
      {
         return LangUtil.get("LINGQU_SHOUYI_ZHENQI");
      }
      
      public static function get FAMILLY_CREATE_INPUT_FAMILLY_NAME() : String
      {
         return LangUtil.get("FAMILLY_CREATE_INPUT_FAMILLY_NAME");
      }
      
      public static function get FAMILLY_MANAGER_SORRY_BUGOU() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_SORRY_BUGOU");
      }
      
      public static function get TROOP_NEAR_SEARCH_NO_CHARS() : String
      {
         return LangUtil.get("TROOP_NEAR_SEARCH_NO_CHARS");
      }
      
      public static function get JOB_EARTHE_NAME() : String
      {
         return LangUtil.get("JOB_EARTHE_NAME");
      }
      
      public static function get THROUGH_SHOULIJIAN_WINDOW_BENCI_XUYAO() : String
      {
         return LangUtil.get("THROUGH_SHOULIJIAN_WINDOW_BENCI_XUYAO");
      }
      
      public static function get PVPBTN_FAMILY() : String
      {
         return LangUtil.get("PVPBTN_FAMILY");
      }
      
      public static function get PRIZE_ONLINE_TITLE_STR() : String
      {
         return LangUtil.get("PRIZE_ONLINE_TITLE_STR");
      }
      
      public static function get FAMILLY_LIST_WINDOW_FAMILLY_NAME() : String
      {
         return LangUtil.get("FAMILLY_LIST_WINDOW_FAMILLY_NAME");
      }
      
      public static function get GATEINFO_GONGLUE() : String
      {
         return LangUtil.get("GATEINFO_GONGLUE");
      }
      
      public static function get PETSKILLRESETWINDOW_RESET_SKILL_STR_3() : String
      {
         return LangUtil.get("PETSKILLRESETWINDOW_RESET_SKILL_STR_3");
      }
      
      public static function get QUEST_ACCEPTED_QUEST_PROMPT() : String
      {
         return LangUtil.get("QUEST_ACCEPTED_QUEST_PROMPT");
      }
      
      public static function get FAMILLY_MANAGER_ZHANGLAO() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_ZHANGLAO");
      }
      
      public static function get GATEINFO_SELECT_DIFFICUTY() : String
      {
         return LangUtil.get("GATEINFO_SELECT_DIFFICUTY");
      }
      
      public static function get QUEST_DIALOG_ZHIXIAN() : String
      {
         return LangUtil.get("QUEST_DIALOG_ZHIXIAN");
      }
      
      public static function get PETSKILLRESETWINDOW_RESET_SKILL_STR_1() : String
      {
         return LangUtil.get("PETSKILLRESETWINDOW_RESET_SKILL_STR_1");
      }
      
      public static function get EQUIPMENT_CAP() : String
      {
         return LangUtil.get("EQUIPMENT_CAP");
      }
      
      public static function get EQUIP_STRENGTH_DESC_TEMPLATE_5_2() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_DESC_TEMPLATE_5_2");
      }
      
      public static function get EQUIP_STRENGTH_DESC_TEMPLATE_5_3() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_DESC_TEMPLATE_5_3");
      }
      
      public static function get TRADE_USER_INFO_BTN_TRADE_INVITE() : String
      {
         return LangUtil.get("TRADE_USER_INFO_BTN_TRADE_INVITE");
      }
      
      public static function get WARNING_NO_JUMP_PATHING() : String
      {
         return LangUtil.get("WARNING_NO_JUMP_PATHING");
      }
      
      public static function get EQUIP_STRENGTH_DESC_TEMPLATE_5_1() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_DESC_TEMPLATE_5_1");
      }
      
      public static function get TROOP_SEARCH_LABEL() : String
      {
         return LangUtil.get("TROOP_SEARCH_LABEL");
      }
      
      public static function get PETSKILLRESETWINDOW_SELECET_PET_STR() : String
      {
         return LangUtil.get("PETSKILLRESETWINDOW_SELECET_PET_STR");
      }
      
      public static function get GUAJI_AUTO_REPLY_MP_LABEL() : String
      {
         return LangUtil.get("GUAJI_AUTO_REPLY_MP_LABEL");
      }
      
      public static function get BUY_AND_SALE_ITEM() : String
      {
         return LangUtil.get("BUY_AND_SALE_ITEM");
      }
      
      public static function get FU_HUO() : String
      {
         return LangUtil.get("FU_HUO");
      }
      
      public static function get EFFOR_WINDOW_MAX_HP() : String
      {
         return LangUtil.get("EFFOR_WINDOW_MAX_HP");
      }
      
      public static function get COUNTDOWN_ACTIVITY() : String
      {
         return LangUtil.get("COUNTDOWN_ACTIVITY");
      }
      
      public static function get PRIZE_VIEW_BAR_CLICK_LINGQU_JIANGLI() : String
      {
         return LangUtil.get("PRIZE_VIEW_BAR_CLICK_LINGQU_JIANGLI");
      }
      
      public static function get PETSKILLRESETWINDOW_TITLE() : String
      {
         return LangUtil.get("PETSKILLRESETWINDOW_TITLE");
      }
      
      public static function get TROOP_CREATE_BUTTON() : String
      {
         return LangUtil.get("TROOP_CREATE_BUTTON");
      }
      
      public static function get PERSONAL_SHOP_10W_HEREINBEFORE_COIN() : String
      {
         return LangUtil.get("PERSONAL_SHOP_10W_HEREINBEFORE_COIN");
      }
      
      public static function get CASH_SHOP_CASH_SHORTAGE() : String
      {
         return LangUtil.get("CASH_SHOP_CASH_SHORTAGE");
      }
      
      public static function get FAMILLY_UPGRADE_WINDOW_DESC_TANPLATE() : String
      {
         return LangUtil.get("FAMILLY_UPGRADE_WINDOW_DESC_TANPLATE");
      }
      
      public static function get QUEST_ITEM_HAND_TITLE() : String
      {
         return LangUtil.get("QUEST_ITEM_HAND_TITLE");
      }
      
      public static function get GUWAN_SHOUJI_WEIMANZU_CONDITION() : String
      {
         return LangUtil.get("GUWAN_SHOUJI_WEIMANZU_CONDITION");
      }
      
      public static function get JINGMAI_SOURCE_SAY_1() : String
      {
         return LangUtil.get("JINGMAI_SOURCE_SAY_1");
      }
      
      public static function get FAMILLY_MANAGER_BUNENG_KAICHU_ZUZHANG() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_BUNENG_KAICHU_ZUZHANG");
      }
      
      public static function get PEIDAI_BANGDING() : String
      {
         return LangUtil.get("PEIDAI_BANGDING");
      }
      
      public static function get PETWINDOW_FANGYUQIANLI_TIP() : String
      {
         return LangUtil.get("PETWINDOW_FANGYUQIANLI_TIP");
      }
      
      public static function get WORLD_MAP_WORLD_MAP() : String
      {
         return LangUtil.get("WORLD_MAP_WORLD_MAP");
      }
      
      public static function get JINGMAI_SOURCE_SAY_6() : String
      {
         return LangUtil.get("JINGMAI_SOURCE_SAY_6");
      }
      
      public static function get SWITCH_ACTION() : String
      {
         return LangUtil.get("SWITCH_ACTION");
      }
      
      public static function get JINGMAI_SOURCE_SAY_2() : String
      {
         return LangUtil.get("JINGMAI_SOURCE_SAY_2");
      }
      
      public static function get JINGMAI_SOURCE_SAY_3() : String
      {
         return LangUtil.get("JINGMAI_SOURCE_SAY_3");
      }
      
      public static function get JINGMAI_SOURCE_SAY_4() : String
      {
         return LangUtil.get("JINGMAI_SOURCE_SAY_4");
      }
      
      public static function get SYSTEM_CONFIG_FORBID_FAMILY_INVITE() : String
      {
         return LangUtil.get("SYSTEM_CONFIG_FORBID_FAMILY_INVITE");
      }
      
      public static function get BIGUAN_DANBEI_LINGQU() : String
      {
         return LangUtil.get("BIGUAN_DANBEI_LINGQU");
      }
      
      public static function get FEED_BACK_BTN_TIP() : String
      {
         return LangUtil.get("FEED_BACK_BTN_TIP");
      }
      
      public static function get FAMILLY_MANAGER_CHANRANG() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_CHANRANG");
      }
      
      public static function get EQUIPMENT_PANTS() : String
      {
         return LangUtil.get("EQUIPMENT_PANTS");
      }
      
      public static function get JINGMAI_SOURCE_SAY_5() : String
      {
         return LangUtil.get("JINGMAI_SOURCE_SAY_5");
      }
      
      public static function get COPY_WINDOW_TITLE() : String
      {
         return LangUtil.get("COPY_WINDOW_TITLE");
      }
      
      public static function get WANG_BOSS_KILL() : String
      {
         return LangUtil.get("WANG_BOSS_KILL");
      }
      
      public static function get PETWINDOW_WU_XING_DESC() : String
      {
         return LangUtil.get("PETWINDOW_WU_XING_DESC");
      }
      
      public static function get STALL_WINDOW_SALE_PET() : String
      {
         return LangUtil.get("STALL_WINDOW_SALE_PET");
      }
      
      public static function get FRIENDCHAT_RECORD() : String
      {
         return LangUtil.get("FRIENDCHAT_RECORD");
      }
      
      public static function get PRIZE_LIMIT_TIME_GIFT_DATE() : String
      {
         return LangUtil.get("PRIZE_LIMIT_TIME_GIFT_DATE");
      }
      
      public static function get SKILL_TYPES_1() : String
      {
         return LangUtil.get("SKILL_TYPES_1");
      }
      
      public static function get SKILL_TYPES_2() : String
      {
         return LangUtil.get("SKILL_TYPES_2");
      }
      
      public static function get BIGUAN_ZIDONG_KAIQI() : String
      {
         return LangUtil.get("BIGUAN_ZIDONG_KAIQI");
      }
      
      public static function get CHAR_ADD_POINT_TIP() : String
      {
         return LangUtil.get("CHAR_ADD_POINT_TIP");
      }
      
      public static function get SHOULIJIAN_PANEL_JIAN_NAME() : String
      {
         return LangUtil.get("SHOULIJIAN_PANEL_JIAN_NAME");
      }
      
      public static function get SHOU_LI_JIAN_TISHENG_WINDOW_TITLE() : String
      {
         return LangUtil.get("SHOU_LI_JIAN_TISHENG_WINDOW_TITLE");
      }
      
      public static function get PERSONAL_SHOP_1000W_HEREINBEFORE_COIN() : String
      {
         return LangUtil.get("PERSONAL_SHOP_1000W_HEREINBEFORE_COIN");
      }
      
      public static function get PRIZE_CODE_WINDOW_INPUT_LIPINMA() : String
      {
         return LangUtil.get("PRIZE_CODE_WINDOW_INPUT_LIPINMA");
      }
      
      public static function get ACTIVITY_LEVEL_LIMIT() : String
      {
         return LangUtil.get("ACTIVITY_LEVEL_LIMIT");
      }
      
      public static function get MTOOTIP_MAX_ENDURE() : String
      {
         return LangUtil.get("MTOOTIP_MAX_ENDURE");
      }
      
      public static function get PERSONAL_SHOP_BEGIN_SHOP() : String
      {
         return LangUtil.get("PERSONAL_SHOP_BEGIN_SHOP");
      }
      
      public static function get COMMON_ITEM_NAMES() : Array
      {
         return [COMMON_ITEM_NAMES_1,COMMON_ITEM_NAMES_2];
      }
      
      public static function get KEYBOARD_SHORTCUT_KEY_AUTO_GUA_JI() : String
      {
         return LangUtil.get("KEYBOARD_SHORTCUT_KEY_AUTO_GUA_JI");
      }
      
      public static function get PET_EQUIP_STRS_1() : String
      {
         return LangUtil.get("PET_EQUIP_STRS_1");
      }
      
      public static function get PET_EQUIP_STRS_2() : String
      {
         return LangUtil.get("PET_EQUIP_STRS_2");
      }
      
      public static function get PET_EQUIP_STRS_3() : String
      {
         return LangUtil.get("PET_EQUIP_STRS_3");
      }
      
      public static function get PET_EQUIP_STRS_4() : String
      {
         return LangUtil.get("PET_EQUIP_STRS_4");
      }
      
      public static function get PET_EQUIP_STRS_5() : String
      {
         return LangUtil.get("PET_EQUIP_STRS_5");
      }
      
      public static function get LABEL_STRINGS_1() : String
      {
         return LangUtil.get("LABEL_STRINGS_1");
      }
      
      public static function get LABEL_STRINGS_2() : String
      {
         return LangUtil.get("LABEL_STRINGS_2");
      }
      
      public static function get LABEL_STRINGS_3() : String
      {
         return LangUtil.get("LABEL_STRINGS_3");
      }
      
      public static function get PERSONAL_SHOP_EACH_CELL_ITEM_COUNT() : String
      {
         return LangUtil.get("PERSONAL_SHOP_EACH_CELL_ITEM_COUNT");
      }
      
      public static function get LABEL_STRINGS_5() : String
      {
         return LangUtil.get("LABEL_STRINGS_5");
      }
      
      public static function get LABEL_STRINGS_6() : String
      {
         return LangUtil.get("LABEL_STRINGS_6");
      }
      
      public static function get COPY_TIME_LEFT() : String
      {
         return LangUtil.get("COPY_TIME_LEFT");
      }
      
      public static function get QUEST_DIALOG_KEJIE() : String
      {
         return LangUtil.get("QUEST_DIALOG_KEJIE");
      }
      
      public static function get LABEL_STRINGS_4() : String
      {
         return LangUtil.get("LABEL_STRINGS_4");
      }
      
      public static function get ITMEWINDOW_STALL() : String
      {
         return LangUtil.get("ITMEWINDOW_STALL");
      }
      
      public static function get CHARACTOR_POPULAR_TIP() : String
      {
         return LangUtil.get("CHARACTOR_POPULAR_TIP");
      }
      
      public static function get PETSKILLRESETWINDOW_SURE_RESET() : String
      {
         return LangUtil.get("PETSKILLRESETWINDOW_SURE_RESET");
      }
      
      public static function get SHOU_LI_JIAN_TISHENG_WINDOW_USE_ALL() : String
      {
         return LangUtil.get("SHOU_LI_JIAN_TISHENG_WINDOW_USE_ALL");
      }
      
      public static function get FAMILLY_MEMBERS_JIESAN_JIAZU() : String
      {
         return LangUtil.get("FAMILLY_MEMBERS_JIESAN_JIAZU");
      }
      
      public static function get CHAT_UIIL_NIDUI() : String
      {
         return LangUtil.get("CHAT_UIIL_NIDUI");
      }
      
      public static function get CHARACTOR_EXP() : String
      {
         return LangUtil.get("CHARACTOR_EXP");
      }
      
      public static function get SKILL_ATTACK_DISTANCE() : Array
      {
         return [SKILL_ATTACK_DISTANCE_1,SKILL_ATTACK_DISTANCE_2,SKILL_ATTACK_DISTANCE_3,SKILL_ATTACK_DISTANCE_4,SKILL_ATTACK_DISTANCE_5];
      }
      
      public static function get FAMILLY_CREATE_NAME_VALIDATE_BTN() : String
      {
         return LangUtil.get("FAMILLY_CREATE_NAME_VALIDATE_BTN");
      }
      
      public static function get TIWEN_WINDOW() : String
      {
         return LangUtil.get("TIWEN_WINDOW");
      }
      
      public static function get CHANNEL_CHANGE_BTN() : String
      {
         return LangUtil.get("CHANNEL_CHANGE_BTN");
      }
      
      public static function get PETWINDOW_LINGQIAOQIANLI_TIP() : String
      {
         return LangUtil.get("PETWINDOW_LINGQIAOQIANLI_TIP");
      }
      
      public static function get RANK_LIST_TONGJIE_BANG() : String
      {
         return LangUtil.get("RANK_LIST_TONGJIE_BANG");
      }
      
      public static function get QUEST_DIALOG_DUIHUA() : String
      {
         return LangUtil.get("QUEST_DIALOG_DUIHUA");
      }
      
      public static function get DIFFICULTY_QUSET() : String
      {
         return LangUtil.get("DIFFICULTY_QUSET");
      }
      
      public static function get FAMILLY_WINDOW_FOUND_TIME() : String
      {
         return LangUtil.get("FAMILLY_WINDOW_FOUND_TIME");
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_6_1() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_6_1");
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_6_2() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_6_2");
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_6_3() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_6_3");
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_6_4() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_6_4");
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_6_5() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_6_5");
      }
      
      public static function get EQUIPMENT_SERIES_TIP() : String
      {
         return LangUtil.get("EQUIPMENT_SERIES_TIP");
      }
      
      public static function get BIGUAN_WINDOW_MINUTE() : String
      {
         return LangUtil.get("BIGUAN_WINDOW_MINUTE");
      }
      
      public static function get EQUIP_STONE_DROP_ITEM_BTN_NAMES() : Array
      {
         return [EQUIP_STONE_DROP_ITEM_BTN_NAMES_1,EQUIP_STONE_DROP_ITEM_BTN_NAMES_2];
      }
      
      public static function get EQUIPMENT_GLOVE() : String
      {
         return LangUtil.get("EQUIPMENT_GLOVE");
      }
      
      public static function get WARNING_NO_JUMP() : String
      {
         return LangUtil.get("WARNING_NO_JUMP");
      }
      
      public static function get QUEST_BTN_TRACK() : String
      {
         return LangUtil.get("QUEST_BTN_TRACK");
      }
      
      public static function get POPUP_TEAM() : String
      {
         return LangUtil.get("POPUP_TEAM");
      }
      
      public static function get SKILL() : String
      {
         return LangUtil.get("SKILL");
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_6_6() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_6_6");
      }
      
      public static function get GUILD_REGALIA_OPTION_TYPES_1() : String
      {
         return LangUtil.get("GUILD_REGALIA_OPTION_TYPES_1");
      }
      
      public static function get GUILD_REGALIA_OPTION_TYPES_2() : String
      {
         return LangUtil.get("GUILD_REGALIA_OPTION_TYPES_2");
      }
      
      public static function get GUILD_REGALIA_OPTION_TYPES_3() : String
      {
         return LangUtil.get("GUILD_REGALIA_OPTION_TYPES_3");
      }
      
      public static function get GUILD_REGALIA_OPTION_TYPES_4() : String
      {
         return LangUtil.get("GUILD_REGALIA_OPTION_TYPES_4");
      }
      
      public static function get BIGUAN_WENXIN_TISHI() : String
      {
         return LangUtil.get("BIGUAN_WENXIN_TISHI");
      }
      
      public static function get DEFFOR_DESINATION_ZIDONG_HUODE() : String
      {
         return LangUtil.get("DEFFOR_DESINATION_ZIDONG_HUODE");
      }
      
      public static function get JOB_WIND_NAME() : String
      {
         return LangUtil.get("JOB_WIND_NAME");
      }
      
      public static function get SHOU_LI_JIAN_TISHENG_WINDOW_USE_ALL_OK() : String
      {
         return LangUtil.get("SHOU_LI_JIAN_TISHENG_WINDOW_USE_ALL_OK");
      }
      
      public static function get GUWAN_SHOUJI_PACK_COUNT() : String
      {
         return LangUtil.get("GUWAN_SHOUJI_PACK_COUNT");
      }
      
      public static function get THROUGHALLMAI_WINDOW_MIDDLE_2() : String
      {
         return LangUtil.get("THROUGHALLMAI_WINDOW_MIDDLE_2");
      }
      
      public static function get PATH_FIND_FAIL() : String
      {
         return LangUtil.get("PATH_FIND_FAIL");
      }
      
      public static function get PRIZE_ONLINE_PANE2_DESC() : String
      {
         return LangUtil.get("PRIZE_ONLINE_PANE2_DESC");
      }
      
      public static function get SYSTEM_CONFIG_HIDE_XIN_TIAO_TIP() : String
      {
         return LangUtil.get("SYSTEM_CONFIG_HIDE_XIN_TIAO_TIP");
      }
      
      public static function get PRIZE_ONLINE_PANE2_BENZHOU_JIANGLI_LINGQU() : String
      {
         return LangUtil.get("PRIZE_ONLINE_PANE2_BENZHOU_JIANGLI_LINGQU");
      }
      
      public static function get QUEST_ITEM_HAND_TITLE_PET() : String
      {
         return LangUtil.get("QUEST_ITEM_HAND_TITLE_PET");
      }
      
      public static function get RANK_PET_WU_XING() : String
      {
         return LangUtil.get("RANK_PET_WU_XING");
      }
      
      public static function get KEYBOARD_SHORTCUT_KEY_UP() : String
      {
         return LangUtil.get("KEYBOARD_SHORTCUT_KEY_UP");
      }
      
      public static function get CHAT_NOT_SELF() : String
      {
         return LangUtil.get("CHAT_NOT_SELF");
      }
      
      public static function get SINGLE_MODEX_MIN_COST_TIMER() : String
      {
         return LangUtil.get("SINGLE_MODEX_MIN_COST_TIMER");
      }
      
      public static function get QUEST_UNACCEPT_QUEST_PROMPT() : String
      {
         return LangUtil.get("QUEST_UNACCEPT_QUEST_PROMPT");
      }
      
      public static function get DEFFOR_DESINATION_SHOW() : String
      {
         return LangUtil.get("DEFFOR_DESINATION_SHOW");
      }
      
      public static function get NOTICE_PLAYER_INFO_WINDOW_FONT() : String
      {
         return LangUtil.get("NOTICE_PLAYER_INFO_WINDOW_FONT");
      }
      
      public static function get GUAJI_KEY_LABEL() : String
      {
         return LangUtil.get("GUAJI_KEY_LABEL");
      }
      
      public static function get FAMILLY_MANAGER_BUNEG_BA_ZIJI_JIA_HAOYOU() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_BUNEG_BA_ZIJI_JIA_HAOYOU");
      }
      
      public static function get CHAR_FIRST_ATTR_DEXTERITY_TIP() : String
      {
         return LangUtil.get("CHAR_FIRST_ATTR_DEXTERITY_TIP");
      }
      
      public static function get PETDATAMANAGER_NEED_LEVEL_PROMPT() : String
      {
         return LangUtil.get("PETDATAMANAGER_NEED_LEVEL_PROMPT");
      }
      
      public static function get TROOP_CONFIRM_BREAK_TIP() : String
      {
         return LangUtil.get("TROOP_CONFIRM_BREAK_TIP");
      }
      
      public static function get PROM_MID_MOB() : String
      {
         return LangUtil.get("PROM_MID_MOB");
      }
      
      public static function get BIGUAN_WINDOW_HOUR() : String
      {
         return LangUtil.get("BIGUAN_WINDOW_HOUR");
      }
      
      public static function get CHARACTOR_ATK() : String
      {
         return LangUtil.get("CHARACTOR_ATK");
      }
      
      public static function get SKILL_STATES_TITLE_0() : String
      {
         return LangUtil.get("SKILL_STATES_TITLE_0");
      }
      
      public static function get SKILL_STATES_TITLE_1() : String
      {
         return LangUtil.get("SKILL_STATES_TITLE_1");
      }
      
      public static function get SKILL_STATES_TITLE_2() : String
      {
         return LangUtil.get("SKILL_STATES_TITLE_2");
      }
      
      public static function get SKILL_STATES_TITLE_3() : String
      {
         return LangUtil.get("SKILL_STATES_TITLE_3");
      }
      
      public static function get SKILL_STATES_TITLE_4() : String
      {
         return LangUtil.get("SKILL_STATES_TITLE_4");
      }
      
      public static function get SKILL_STATES_TITLE_5() : String
      {
         return LangUtil.get("SKILL_STATES_TITLE_5");
      }
      
      public static function get QUEST_FINISHED_QUEST_PROMPT() : String
      {
         return LangUtil.get("QUEST_FINISHED_QUEST_PROMPT");
      }
      
      public static function get WORLD_MAP_SAY() : String
      {
         return LangUtil.get("WORLD_MAP_SAY");
      }
      
      public static function get GUWAN_SHOUJI_REFER_KAPIAN_SAY() : String
      {
         return LangUtil.get("GUWAN_SHOUJI_REFER_KAPIAN_SAY");
      }
      
      public static function get COPY_DENGJI_TAIDI() : String
      {
         return LangUtil.get("COPY_DENGJI_TAIDI");
      }
      
      public static function get SKILL_STATES_TITLE_6() : String
      {
         return LangUtil.get("SKILL_STATES_TITLE_6");
      }
      
      public static function get FAMILLY_LIST_WINDOW_SHOW() : String
      {
         return LangUtil.get("FAMILLY_LIST_WINDOW_SHOW");
      }
      
      public static function get DEFFOR_DESINATION_WINDOW_TITLE() : String
      {
         return LangUtil.get("DEFFOR_DESINATION_WINDOW_TITLE");
      }
      
      public static function get PETWINDOW_LVSE_PROP_TIP() : String
      {
         return LangUtil.get("PETWINDOW_LVSE_PROP_TIP");
      }
      
      public static function get ITEM_ATTR_NAME_DEF() : String
      {
         return LangUtil.get("ITEM_ATTR_NAME_DEF");
      }
      
      public static function get CHARACTOR_SPOUSE() : String
      {
         return LangUtil.get("CHARACTOR_SPOUSE");
      }
      
      public static function get CUE_GRID_TYPE_NAMES_HAOYOU() : String
      {
         return LangUtil.get("CUE_GRID_TYPE_NAMES_HAOYOU");
      }
      
      public static function get REGIT_BTN() : String
      {
         return LangUtil.get("REGIT_BTN");
      }
      
      public static function get LOGIN_SYSTEM_FULL() : String
      {
         return LangUtil.get("LOGIN_SYSTEM_FULL");
      }
      
      public static function get YU_LIAN_TAB_BUTTON_NAMES_2() : String
      {
         return LangUtil.get("YU_LIAN_TAB_BUTTON_NAMES_2");
      }
      
      public static function get ORIGIN_RELIVE_PROMPT() : String
      {
         return LangUtil.get("ORIGIN_RELIVE_PROMPT");
      }
      
      public static function get EQUIPMENT_STRENGTH_TIP() : String
      {
         return LangUtil.get("EQUIPMENT_STRENGTH_TIP");
      }
      
      public static function get CHARACTOR_AVD() : String
      {
         return LangUtil.get("CHARACTOR_AVD");
      }
      
      public static function get FOUND_ROAD_BUTTON_LABEL() : String
      {
         return LangUtil.get("FOUND_ROAD_BUTTON_LABEL");
      }
      
      public static function get YU_LIAN_TAB_BUTTON_NAMES_3() : String
      {
         return LangUtil.get("YU_LIAN_TAB_BUTTON_NAMES_3");
      }
      
      public static function get MTOOTIP_JIANG_ZAI() : String
      {
         return LangUtil.get("MTOOTIP_JIANG_ZAI");
      }
      
      public static function get JOB_WATER_NAME() : String
      {
         return LangUtil.get("JOB_WATER_NAME");
      }
      
      public static function get YU_LIAN_TAB_BUTTON_NAMES_1() : String
      {
         return LangUtil.get("YU_LIAN_TAB_BUTTON_NAMES_1");
      }
      
      public static function get CHARACTOR_POPULAR() : String
      {
         return LangUtil.get("CHARACTOR_POPULAR");
      }
      
      public static function get FAMILLY_MANAGER_GONGXIAN_SHU_SUCCESS() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_GONGXIAN_SHU_SUCCESS");
      }
      
      public static function get FAMILLY_MANAGER_YIBEI_KAICHU() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_YIBEI_KAICHU");
      }
      
      public static function get CHOICE_LIBAO_TITLE() : String
      {
         return LangUtil.get("CHOICE_LIBAO_TITLE");
      }
      
      public static function get TIWEN_WINDOW_ISSUE() : String
      {
         return LangUtil.get("TIWEN_WINDOW_ISSUE");
      }
      
      public static function get ENLARGE_ALTER_COUNT() : String
      {
         return LangUtil.get("ENLARGE_ALTER_COUNT");
      }
      
      public static function get REQUIRE_QUSET_MAX() : String
      {
         return LangUtil.get("REQUIRE_QUSET_MAX");
      }
      
      public static function get EFFOR_WINDOW_DIANJUAN() : String
      {
         return LangUtil.get("EFFOR_WINDOW_DIANJUAN");
      }
      
      public static function get FAMILLY_MANAGER_GUWEN() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_GUWEN");
      }
      
      public static function get MENU_XIAOHUI() : String
      {
         return LangUtil.get("MENU_XIAOHUI");
      }
      
      public static function get QUEST_TIP_GIVE_UP() : String
      {
         return LangUtil.get("QUEST_TIP_GIVE_UP");
      }
      
      public static function get CHAR_TAB_BTN2() : Array
      {
         return [CHAR_TAB_BTN_1,CHAR_TAB_BTN_2,CHAR_TAB_BTN_3,CHAR_TAB_BTN_4];
      }
      
      public static function get PETWINDOW_GONGJIQIANLI() : String
      {
         return LangUtil.get("PETWINDOW_GONGJIQIANLI");
      }
      
      public static function get JINGMAI_SOURCE_HUN_SHANG_MEN() : String
      {
         return LangUtil.get("JINGMAI_SOURCE_HUN_SHANG_MEN");
      }
      
      public static function get COMMON_ANIMAL() : String
      {
         return LangUtil.get("COMMON_ANIMAL");
      }
      
      public static function get ENLARGE_PACK_COUNT_PET() : String
      {
         return LangUtil.get("ENLARGE_PACK_COUNT_PET");
      }
      
      public static function get WASH_POINT_BTN_START() : String
      {
         return LangUtil.get("WASH_POINT_BTN_START");
      }
      
      public static function get FRIEND_SWEETEN() : String
      {
         return LangUtil.get("FRIEND_SWEETEN");
      }
      
      public static function get SHOULIJIAN_PANEL_CURRENT_CHUFA_JILV() : String
      {
         return LangUtil.get("SHOULIJIAN_PANEL_CURRENT_CHUFA_JILV");
      }
      
      public static function get REMITMAP_WINDOW_REP_LEVEL() : String
      {
         return LangUtil.get("REMITMAP_WINDOW_REP_LEVEL");
      }
      
      public static function get SHOUYI_EXPERIENCE() : String
      {
         return LangUtil.get("SHOUYI_EXPERIENCE");
      }
      
      public static function get COPY_CELL_TEAM() : String
      {
         return LangUtil.get("COPY_CELL_TEAM");
      }
      
      public static function get CHAR_RECOMMEND_POINT_TIP() : String
      {
         return LangUtil.get("CHAR_RECOMMEND_POINT_TIP");
      }
      
      public static function get ACTIVITY_COPY_OPTIONS() : Array
      {
         return [ACTIVITY_COPY_OPTIONS_1,ACTIVITY_COPY_OPTIONS_2,ACTIVITY_COPY_OPTIONS_3];
      }
      
      public static function get FAMILLY_LIST_WINDOW_ZIDONG_TONGYI() : String
      {
         return LangUtil.get("FAMILLY_LIST_WINDOW_ZIDONG_TONGYI");
      }
      
      public static function get PLAYER_SHOP_REVENUE_ARTICLE() : String
      {
         return LangUtil.get("PLAYER_SHOP_REVENUE_ARTICLE");
      }
      
      public static function get KEYBOARD_SHORTCUT_CHAT_PANE_ZOOM() : String
      {
         return LangUtil.get("KEYBOARD_SHORTCUT_CHAT_PANE_ZOOM");
      }
      
      public static function get ITEM_ATTR_NAME_WLK_SPEED() : String
      {
         return LangUtil.get("ITEM_ATTR_NAME_WLK_SPEED");
      }
      
      public static function get EQUIPMENT_WATK() : String
      {
         return LangUtil.get("EQUIPMENT_WATK");
      }
      
      public static function get ZUGONGLING_WINDOW_SORRY_BUNENG_GONGXIAN() : String
      {
         return LangUtil.get("ZUGONGLING_WINDOW_SORRY_BUNENG_GONGXIAN");
      }
      
      public static function get FAMILLY_LIST_WINDOW_BOSS() : String
      {
         return LangUtil.get("FAMILLY_LIST_WINDOW_BOSS");
      }
      
      public static function get MENU_XIANGQIANGOUYU() : String
      {
         return LangUtil.get("MENU_XIANGQIANGOUYU");
      }
      
      public static function get AREA_NAME() : String
      {
         return LangUtil.get("AREA_NAME");
      }
      
      public static function get FRIEND_TAB_LASH_CLEAN() : String
      {
         return LangUtil.get("FRIEND_TAB_LASH_CLEAN");
      }
      
      public static function get JINGMAI_SOURCE_LI_JING_MEN_2() : String
      {
         return LangUtil.get("JINGMAI_SOURCE_LI_JING_MEN_2");
      }
      
      public static function get MENU_SHIYONG() : String
      {
         return LangUtil.get("MENU_SHIYONG");
      }
      
      public static function get TROOP_NEAR_LEADER_LABEL() : String
      {
         return LangUtil.get("TROOP_NEAR_LEADER_LABEL");
      }
      
      public static function get SYSTEM_CONFIG_CLOSE_LingQi_TeXiao() : String
      {
         return LangUtil.get("SYSTEM_CONFIG_CLOSE_LINGQI_TEXIAO");
      }
      
      public static function get EQUIP_STONE_TEXTS_1() : String
      {
         return LangUtil.get("EQUIP_STONE_TEXTS_1");
      }
      
      public static function get EQUIP_STONE_TEXTS_2() : String
      {
         return LangUtil.get("EQUIP_STONE_TEXTS_2");
      }
      
      public static function get EQUIP_STONE_TEXTS_3() : String
      {
         return LangUtil.get("EQUIP_STONE_TEXTS_3");
      }
      
      public static function get EQUIP_STONE_TEXTS_4() : String
      {
         return LangUtil.get("EQUIP_STONE_TEXTS_4");
      }
      
      public static function get SYSTEM_CONFIG_SHORTCUT_KEY_SET_BTN() : String
      {
         return LangUtil.get("SYSTEM_CONFIG_SHORTCUT_KEY_SET_BTN");
      }
      
      public static function get SMALL_MAP_BTN_WORLD() : String
      {
         return LangUtil.get("SMALL_MAP_BTN_WORLD");
      }
      
      public static function get FAMILLY_CREATE_TIAOJIAN() : String
      {
         return LangUtil.get("FAMILLY_CREATE_TIAOJIAN");
      }
      
      public static function get FAMILLY_GONGXIAN_WINDOW_ZUSHU() : String
      {
         return LangUtil.get("FAMILLY_GONGXIAN_WINDOW_ZUSHU");
      }
      
      public static function get EQUIP_STONE_TEXTS_5() : String
      {
         return LangUtil.get("EQUIP_STONE_TEXTS_5");
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_2_1() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_2_1");
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_2_2() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_2_2");
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_2_3() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_2_3");
      }
      
      public static function get TROOP_NEAR_APPLY_BTN() : String
      {
         return LangUtil.get("TROOP_NEAR_APPLY_BTN");
      }
      
      public static function get TRADE_QUID_PRO_QUO() : String
      {
         return LangUtil.get("TRADE_QUID_PRO_QUO");
      }
      
      public static function get FUBENLING_COME_INTO_COPY() : String
      {
         return LangUtil.get("FUBENLING_COME_INTO_COPY");
      }
      
      public static function get EQUIPMENT_IDENTIFYINFO_TIP() : String
      {
         return LangUtil.get("EQUIPMENT_IDENTIFYINFO_TIP");
      }
      
      public static function trimRight(param1:String) : String
      {
         var _loc2_:int = param1.length - 1;
         var _loc3_:String = "";
         var _loc4_:int = param1.length - 1;
         while(_loc4_ >= 0)
         {
            _loc3_ = param1.charAt(_loc4_);
            if(_loc3_ != " ")
            {
               _loc2_ = _loc4_;
               break;
            }
            _loc4_--;
         }
         return param1.substring(0,_loc2_ + 1);
      }
      
      public static function get PETWINDOW_LEVEL_DESC() : String
      {
         return LangUtil.get("PETWINDOW_LEVEL_DESC");
      }
      
      public static function get WANG_BOSS_CELL_JI() : String
      {
         return LangUtil.get("WANG_BOSS_CELL_JI");
      }
      
      public static function get MI_JI_LOAGING_NAME() : String
      {
         return LangUtil.get("MI_JI_LOAGING_NAME");
      }
      
      public static function get REMITCOPY_COPY_NAME() : String
      {
         return LangUtil.get("REMITCOPY_COPY_NAME");
      }
      
      public static function get JINGMAI_SOURCE_LI_SI_MEN() : String
      {
         return LangUtil.get("JINGMAI_SOURCE_LI_SI_MEN");
      }
      
      public static function get POPUP_QUERY() : String
      {
         return LangUtil.get("POPUP_QUERY");
      }
      
      public static function get SKILL_STUDY_REQ_LEVEL() : String
      {
         return LangUtil.get("SKILL_STUDY_REQ_LEVEL");
      }
      
      public static function get PETWINDOW_CHANGE_NAME_OPERATION_PROMPT_1() : String
      {
         return LangUtil.get("PETWINDOW_CHANGE_NAME_OPERATION_PROMPT_1");
      }
      
      public static function get POPUP_BLACK2() : String
      {
         return LangUtil.get("POPUP_BLACK2");
      }
      
      public static function get CHAT_UIIL_SAY() : String
      {
         return LangUtil.get("CHAT_UIIL_SAY");
      }
      
      public static function get CASH_SHOP_PAY() : String
      {
         return LangUtil.get("CASH_SHOP_PAY");
      }
      
      public static function get COMMON_CANCEL() : String
      {
         return LangUtil.get("COMMON_CANCEL");
      }
      
      public static function get SERVER_NOTICE() : String
      {
         return LangUtil.get("SERVER_NOTICE");
      }
      
      public static function get EQUIPMENT_SHIELD() : String
      {
         return LangUtil.get("EQUIPMENT_SHIELD");
      }
      
      public static function get SAVE_MONEY() : String
      {
         return LangUtil.get("SAVE_MONEY");
      }
      
      public static function get STALL_LIST_WINDOW_PROGRESS() : String
      {
         return LangUtil.get("STALL_LIST_WINDOW_PROGRESS");
      }
      
      public static function get MENDETC_WINDOW_TITLE() : String
      {
         return LangUtil.get("MENDETC_WINDOW_TITLE");
      }
      
      public static function get WANG_BOSS_TIP() : String
      {
         return LangUtil.get("WANG_BOSS_TIP");
      }
      
      public static function get SHOULIJIAN_PANEL_YIXIULIAN() : String
      {
         return LangUtil.get("SHOULIJIAN_PANEL_YIXIULIAN");
      }
      
      public static function get WHISPER() : String
      {
         return LangUtil.get("WHISPER");
      }
      
      public static function get BIGUAN_SHUANGBEI_LINGQU() : String
      {
         return LangUtil.get("BIGUAN_SHUANGBEI_LINGQU");
      }
      
      public static function get MATTER_INFO() : String
      {
         return LangUtil.get("MATTER_INFO");
      }
      
      public static function get COMMON_EXPAND() : String
      {
         return LangUtil.get("COMMON_EXPAND");
      }
      
      public static function get FAMILLY_FLAG_WINDOW_XIUFU_FLAG() : String
      {
         return LangUtil.get("FAMILLY_FLAG_WINDOW_XIUFU_FLAG");
      }
      
      public static function get ACTIVITY_NO_LIMIT_LEVEL() : String
      {
         return LangUtil.get("ACTIVITY_NO_LIMIT_LEVEL");
      }
      
      public static function get KEYBOARD_TIP_SAVE_ALL_EDIT() : String
      {
         return LangUtil.get("KEYBOARD_TIP_SAVE_ALL_EDIT");
      }
      
      public static function get YAOQING_SHUANGXIU_WINDOW_SAY() : String
      {
         return LangUtil.get("YAOQING_SHUANGXIU_WINDOW_SAY");
      }
      
      public static function get EFFOR_WINDOW_AWARD_TESHU() : String
      {
         return LangUtil.get("EFFOR_WINDOW_AWARD_TESHU");
      }
      
      public static function get QUEST_TRACK() : String
      {
         return LangUtil.get("QUEST_TRACK");
      }
      
      public static function get WENXIN_TISHI() : String
      {
         return LangUtil.get("WENXIN_TISHI");
      }
      
      public static function get KEYBOARD_SHORTCUT_KEY_LEFT() : String
      {
         return LangUtil.get("KEYBOARD_SHORTCUT_KEY_LEFT");
      }
      
      public static function get WEEKLY_QUEST() : String
      {
         return LangUtil.get("WEEKLY_QUEST");
      }
      
      public static function get WASH_POINT_TIP() : String
      {
         return LangUtil.get("WASH_POINT_TIP");
      }
      
      public static function get RANK_PET_DEF() : String
      {
         return LangUtil.get("RANK_PET_DEF");
      }
      
      public static function get JIAHUI_NAME_PROMPT() : String
      {
         return LangUtil.get("JIAHUI_NAME_PROMPT");
      }
      
      public static function get PRIZE_VIEW_DETAIL_WINDOW_SAY() : String
      {
         return LangUtil.get("PRIZE_VIEW_DETAIL_WINDOW_SAY");
      }
      
      public static function get PERSONAL_SHOP_UNIT_PRICE() : String
      {
         return LangUtil.get("PERSONAL_SHOP_UNIT_PRICE");
      }
      
      public static function get JINGMAI_SOURCE_SHANG_MEN() : String
      {
         return LangUtil.get("JINGMAI_SOURCE_SHANG_MEN");
      }
      
      public static function get CHARACTOR_JOB() : String
      {
         return LangUtil.get("CHARACTOR_JOB");
      }
      
      public static function get PROM_YUANBAO_GET() : String
      {
         return LangUtil.get("PROM_YUANBAO_GET");
      }
      
      public static function get KEYBOARD_SHORTCUT_KEY_PICK() : String
      {
         return LangUtil.get("KEYBOARD_SHORTCUT_KEY_PICK");
      }
      
      public static function get RANK_PET_DEX() : String
      {
         return LangUtil.get("RANK_PET_DEX");
      }
      
      public static function get DETAILS_TIMES_BSK() : String
      {
         return LangUtil.get("DETAILS_TIMES_BSK");
      }
      
      public static function get QUEST_HORTATION() : String
      {
         return LangUtil.get("QUEST_HORTATION");
      }
      
      public static function get SHOULIJIAN_YI_DA_PING_JIN() : String
      {
         return LangUtil.get("SHOULIJIAN_YI_DA_PING_JIN");
      }
      
      public static function get FAMILLY_MEMBERS_SKILL_CENGSHU() : String
      {
         return LangUtil.get("FAMILLY_MEMBERS_SKILL_CENGSHU");
      }
      
      public static function get PETLAYERTAB_JIN_JIE_TI_SHI() : String
      {
         return LangUtil.get("PETLAYERTAB_JIN_JIE_TI_SHI");
      }
      
      public static function get TRADE_INPUT_YUANBAO() : String
      {
         return LangUtil.get("TRADE_INPUT_YUANBAO");
      }
      
      public static function get FAMILLY__WINDOW_SHENGJI() : String
      {
         return LangUtil.get("FAMILLY__WINDOW_SHENGJI");
      }
      
      public static function get CHAR_SECOND_ATTR_MOVE_SPEED_TIP() : String
      {
         return LangUtil.get("CHAR_SECOND_ATTR_MOVE_SPEED_TIP");
      }
      
      public static function get STORAGE_SAVE_MONEY() : String
      {
         return LangUtil.get("STORAGE_SAVE_MONEY");
      }
      
      public static function get REMITCOPYCELL_WEI_XIANG_YING() : String
      {
         return LangUtil.get("REMITCOPYCELL_WEI_XIANG_YING");
      }
      
      public static function get FRIEND_QUERY() : String
      {
         return LangUtil.get("FRIEND_QUERY");
      }
      
      public static function get PETSTRONGTAB_STRONG_DESC_1() : String
      {
         return LangUtil.get("PETSTRONGTAB_STRONG_DESC_1");
      }
      
      public static function get FAMILLY_MANAGER_SORRY_YOU_JIAZU() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_SORRY_YOU_JIAZU");
      }
      
      public static function get PETSTRONGTAB_STRONG_DESC_3() : String
      {
         return LangUtil.get("PETSTRONGTAB_STRONG_DESC_3");
      }
      
      public static function get REFRESH_WINDOW_DISCONNECT() : String
      {
         return LangUtil.get("REFRESH_WINDOW_DISCONNECT");
      }
      
      public static function get PETSTRONGTAB_STRONG_DESC_5() : String
      {
         return LangUtil.get("PETSTRONGTAB_STRONG_DESC_5");
      }
      
      public static function get SYSTEM_CONFIG_CLOSE_ACTION_MUSIC() : String
      {
         return LangUtil.get("SYSTEM_CONFIG_CLOSE_ACTION_MUSIC");
      }
      
      public static function get CHARACTOR_SPOUSE_TIP() : String
      {
         return LangUtil.get("CHARACTOR_SPOUSE_TIP");
      }
      
      public static function get PETSTRONGTAB_STRONG_DESC_8() : String
      {
         return LangUtil.get("PETSTRONGTAB_STRONG_DESC_8");
      }
      
      public static function get FAMILLY_LIST_WINDOW_ZU_ZHANG() : String
      {
         return LangUtil.get("FAMILLY_LIST_WINDOW_ZU_ZHANG");
      }
      
      public static function get FAMILLY_MANAGER_LAST_OFFLIAN_TIME() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_LAST_OFFLIAN_TIME");
      }
      
      public static function get PETSTRONGTAB_STRONG_DESC_4() : String
      {
         return LangUtil.get("PETSTRONGTAB_STRONG_DESC_4");
      }
      
      public static function get SKILL_STATES() : Array
      {
         return [{
            "id":0,
            "title":SKILL_STATES_TITLE_0,
            "reqFloorCount":SkillJingJie.JINGJIE_1
         },{
            "id":1,
            "title":SKILL_STATES_TITLE_1,
            "reqFloorCount":SkillJingJie.JINGJIE_2
         },{
            "id":2,
            "title":SKILL_STATES_TITLE_2,
            "reqFloorCount":SkillJingJie.JINGJIE_3
         },{
            "id":3,
            "title":SKILL_STATES_TITLE_3,
            "reqFloorCount":SkillJingJie.JINGJIE_4
         },{
            "id":4,
            "title":SKILL_STATES_TITLE_4,
            "reqFloorCount":SkillJingJie.JINGJIE_5
         },{
            "id":5,
            "title":SKILL_STATES_TITLE_5,
            "reqFloorCount":SkillJingJie.JINGJIE_6
         },{
            "id":6,
            "title":SKILL_STATES_TITLE_6,
            "reqFloorCount":SkillJingJie.JINGJIE_7
         }];
      }
      
      public static function get KEYBOARD_SHORTCUT_KEY_TROOP() : String
      {
         return LangUtil.get("KEYBOARD_SHORTCUT_KEY_TROOP");
      }
      
      public static function get FAMILLY_MANAGER_TONGYI_JIARU() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_TONGYI_JIARU");
      }
      
      public static function get PETSTRONGTAB_STRONG_DESC_9() : String
      {
         return LangUtil.get("PETSTRONGTAB_STRONG_DESC_9");
      }
      
      public static function get PETSTRONGTAB_STRONG_DESC_2() : String
      {
         return LangUtil.get("PETSTRONGTAB_STRONG_DESC_2");
      }
      
      public static function get CHAR_OPEN_SHOULIJIAN_TAB_PRPMPT() : String
      {
         return LangUtil.get("CHAR_OPEN_SHOULIJIAN_TAB_PRPMPT");
      }
      
      public static function get TYPE_CN_CONTENT_2() : String
      {
         return LangUtil.get("TYPE_CN_CONTENT_2");
      }
      
      public static function get SKILL_STUDY_CONDITION() : String
      {
         return LangUtil.get("SKILL_STUDY_CONDITION");
      }
      
      public static function get QUEST_DESCRIPTION() : String
      {
         return LangUtil.get("QUEST_DESCRIPTION");
      }
      
      public static function get TYPE_CN_CONTENT_5() : String
      {
         return LangUtil.get("TYPE_CN_CONTENT_5");
      }
      
      public static function get TYPE_CN_CONTENT_6() : String
      {
         return LangUtil.get("TYPE_CN_CONTENT_6");
      }
      
      public static function get TYPE_CN_CONTENT_7() : String
      {
         return LangUtil.get("TYPE_CN_CONTENT_7");
      }
      
      public static function get TYPE_CN_CONTENT_1() : String
      {
         return LangUtil.get("TYPE_CN_CONTENT_1");
      }
      
      public static function get TYPE_CN_CONTENT_9() : String
      {
         return LangUtil.get("TYPE_CN_CONTENT_9");
      }
      
      public static function get TYPE_CN_CONTENT_3() : String
      {
         return LangUtil.get("TYPE_CN_CONTENT_3");
      }
      
      public static function get ITEM_TIP_DROP() : String
      {
         return LangUtil.get("ITEM_TIP_DROP");
      }
      
      public static function get DEBASE_DIFFICULTY_QUSET() : String
      {
         return LangUtil.get("DEBASE_DIFFICULTY_QUSET");
      }
      
      public static function get QUEST_NAME() : String
      {
         return LangUtil.get("QUEST_NAME");
      }
      
      public static function get PETSTRONGTAB_STRONG_DESC_7() : String
      {
         return LangUtil.get("PETSTRONGTAB_STRONG_DESC_7");
      }
      
      public static function get SKILL_UPGRADE_CONDITION() : String
      {
         return LangUtil.get("SKILL_UPGRADE_CONDITION");
      }
      
      public static function get TYPE_CN_CONTENT_4() : String
      {
         return LangUtil.get("TYPE_CN_CONTENT_4");
      }
      
      public static function get PLAYER_SHOP_SELLING_PRICE() : String
      {
         return LangUtil.get("PLAYER_SHOP_SELLING_PRICE");
      }
      
      public static function get TISHENG_RENSHU() : String
      {
         return LangUtil.get("TISHENG_RENSHU");
      }
      
      public static function get MENU_BAOSHIXIANGQIAN() : String
      {
         return LangUtil.get("MENU_BAOSHIXIANGQIAN");
      }
      
      public static function get TYPE_CN_CONTENT_8() : String
      {
         return LangUtil.get("TYPE_CN_CONTENT_8");
      }
      
      public static function get TROOP_MENU_ADD_FRIEND() : String
      {
         return LangUtil.get("TROOP_MENU_ADD_FRIEND");
      }
      
      public static function get BA_MEN_JINDU() : String
      {
         return LangUtil.get("BA_MEN_JINDU");
      }
      
      public static function get SHOULIJIAN_PANEL_XIULIAN_DENGJI() : String
      {
         return LangUtil.get("SHOULIJIAN_PANEL_XIULIAN_DENGJI");
      }
      
      public static function get EQUIPMENT_IDENTIFY_TIP() : String
      {
         return LangUtil.get("EQUIPMENT_IDENTIFY_TIP");
      }
      
      public static function get PETSTRONGTAB_STRONG_DESC_6() : String
      {
         return LangUtil.get("PETSTRONGTAB_STRONG_DESC_6");
      }
      
      public static function get CHARACTOR_POTENTIAL() : String
      {
         return LangUtil.get("CHARACTOR_POTENTIAL");
      }
      
      public static function get FAMILLY_CREATE() : String
      {
         return LangUtil.get("FAMILLY_CREATE");
      }
      
      public static function get BIGUAN_DANGQIAN_SHOUYI() : String
      {
         return LangUtil.get("BIGUAN_DANGQIAN_SHOUYI");
      }
      
      public static function get FAMILLY_MANAGER_JIAHUI_SHUXING_JIACHENG() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_JIAHUI_SHUXING_JIACHENG");
      }
      
      public static function get TRADE_INPUT_COIN() : String
      {
         return LangUtil.get("TRADE_INPUT_COIN");
      }
      
      public static function get XINFA_SAY() : String
      {
         return LangUtil.get("XINFA_SAY");
      }
      
      public static function get CURRENT_SWORDSMAN() : String
      {
         return LangUtil.get("CURRENT_SWORDSMAN");
      }
      
      public static function get PRIVATELY_CHAT() : String
      {
         return LangUtil.get("PRIVATELY_CHAT");
      }
      
      public static function get COPY_SAY() : String
      {
         return LangUtil.get("COPY_SAY");
      }
      
      public static function get FAMILLY_LIST_WINDOW_ICON() : String
      {
         return LangUtil.get("FAMILLY_LIST_WINDOW_ICON");
      }
      
      public static function get SHOULIJIAN_PANEL_ATTACK_ABILTY() : String
      {
         return LangUtil.get("SHOULIJIAN_PANEL_ATTACK_ABILTY");
      }
      
      public static function get PETFAITHTAB_TI_LI_MAN_PROMPT() : String
      {
         return LangUtil.get("PETFAITHTAB_TI_LI_MAN_PROMPT");
      }
      
      public static function get PRIZE_UNGETED() : String
      {
         return LangUtil.get("PRIZE_UNGETED");
      }
      
      public static function get PETSTRONGTAB_XING_YUN_FU() : String
      {
         return LangUtil.get("PETSTRONGTAB_XING_YUN_FU");
      }
      
      public static function get COMMON_JI() : String
      {
         return LangUtil.get("COMMON_JI");
      }
      
      public static function get TIME_HOUR() : String
      {
         return LangUtil.get("TIME_HOUR");
      }
      
      public static function get JINGMAI_SOURCE_HUN_DU_MEN() : String
      {
         return LangUtil.get("JINGMAI_SOURCE_HUN_DU_MEN");
      }
      
      public static function get PROCEEDS_EVERYDAY() : String
      {
         return LangUtil.get("PROCEEDS_EVERYDAY");
      }
      
      public static function get GUWAN_SHOUJI_WEIWAN_CHENG() : String
      {
         return LangUtil.get("GUWAN_SHOUJI_WEIWAN_CHENG");
      }
      
      public static function get SHUANGXIU_WINDOW_SAY1() : String
      {
         return LangUtil.get("SHUANGXIU_WINDOW_SAY1");
      }
      
      public static function get SHUANGXIU_WINDOW_SAY2() : String
      {
         return LangUtil.get("SHUANGXIU_WINDOW_SAY2");
      }
      
      public static function get SHUANGXIU_WINDOW_SAY3() : String
      {
         return LangUtil.get("SHUANGXIU_WINDOW_SAY3");
      }
      
      public static function get PETWINDOW_EXP_DESC() : String
      {
         return LangUtil.get("PETWINDOW_EXP_DESC");
      }
      
      public static function get SHOULIJIAN_PANEL_PIN_JIE() : String
      {
         return LangUtil.get("SHOULIJIAN_PANEL_PIN_JIE");
      }
      
      public static function get COMMON_TIP() : String
      {
         return LangUtil.get("COMMON_TIP");
      }
      
      public static function get EQUIP_STRENGTH_STRENGTH_BTN_NAMES_1() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_STRENGTH_BTN_NAMES_1");
      }
      
      public static function get EQUIP_STRENGTH_STRENGTH_BTN_NAMES_2() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_STRENGTH_BTN_NAMES_2");
      }
      
      public static function get EQUIP_STRENGTH_STRENGTH_BTN_NAMES_3() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_STRENGTH_BTN_NAMES_3");
      }
      
      public static function get EQUIP_STRENGTH_STRENGTH_BTN_NAMES_4() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_STRENGTH_BTN_NAMES_4");
      }
      
      public static function get CHAR_OTHER_TAB_BTN_1() : String
      {
         return LangUtil.get("CHAR_OTHER_TAB_BTN_1");
      }
      
      public static function get CHAR_OTHER_TAB_BTN_2() : String
      {
         return LangUtil.get("CHAR_OTHER_TAB_BTN_2");
      }
      
      public static function get CHAR_OTHER_TAB_BTN_3() : String
      {
         return LangUtil.get("CHAR_OTHER_TAB_BTN_3");
      }
      
      public static function get QUEST_ENCOURAGE() : String
      {
         return LangUtil.get("QUEST_ENCOURAGE");
      }
      
      public static function get FAMILLY_FLAG_WINDOW_MIAN() : String
      {
         return LangUtil.get("FAMILLY_FLAG_WINDOW_MIAN");
      }
      
      public static function get EQUIP_STRENGTH_STRENGTH_BTN_NAMES_5() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_STRENGTH_BTN_NAMES_5");
      }
      
      public static function get FAMILLY_GONGXIAN_WINDOW_MONEY() : String
      {
         return LangUtil.get("FAMILLY_GONGXIAN_WINDOW_MONEY");
      }
      
      public static function get ENLARGE_WINDOW_TITLE() : String
      {
         return LangUtil.get("ENLARGE_WINDOW_TITLE");
      }
      
      public static function get DAILY_QUSET_WINDOW_TITLE() : String
      {
         return LangUtil.get("DAILY_QUSET_WINDOW_TITLE");
      }
      
      public static function trim(param1:String) : String
      {
         return trimLeft(trimRight(param1));
      }
      
      public static function get CHANG_TONG() : String
      {
         return LangUtil.get("CHANG_TONG");
      }
      
      public static function get CHONG_MAI_WINDOW_SORRY_WUPIN_BUGOU() : String
      {
         return LangUtil.get("CHONG_MAI_WINDOW_SORRY_WUPIN_BUGOU");
      }
      
      public static function get SKILL_TOOLTIP_REQ_SKILL_BOOK() : String
      {
         return LangUtil.get("SKILL_TOOLTIP_REQ_SKILL_BOOK");
      }
      
      public static function get SYSTEM_CONFIG_HIDE_QUEST_TRACKER_WINDOW() : String
      {
         return LangUtil.get("SYSTEM_CONFIG_HIDE_QUEST_TRACKER_WINDOW");
      }
      
      public static function get XIU_XING() : String
      {
         return LangUtil.get("XIU_XING");
      }
      
      public static function get ZAN_SHI_WEI_KAI_FANG() : String
      {
         return LangUtil.get("ZAN_SHI_WEI_KAI_FANG");
      }
      
      public static function get SHOW_ONLINE_FRIEND() : String
      {
         return LangUtil.get("SHOW_ONLINE_FRIEND");
      }
      
      public static function get ENLARGE_WANT_COUNT() : String
      {
         return LangUtil.get("ENLARGE_WANT_COUNT");
      }
      
      public static function get EQUIPMENT_INC_MAGIC_AVOID() : String
      {
         return LangUtil.get("EQUIPMENT_INC_MAGIC_AVOID");
      }
      
      public static function get SYSTEM_CONFIG_HIDE_OTHER_MO_FA_TEXIAO_TIP() : String
      {
         return LangUtil.get("SYSTEM_CONFIG_HIDE_OTHER_MO_FA_TEXIAO_TIP");
      }
      
      public static function get QIANGHUA_EQP() : String
      {
         return LangUtil.get("QIANGHUA_EQP");
      }
      
      public static function get FRIEND_ADD_FRIEND() : String
      {
         return LangUtil.get("FRIEND_ADD_FRIEND");
      }
      
      public static function get FAMILLY_MEMBERS_ALL() : String
      {
         return LangUtil.get("FAMILLY_MEMBERS_ALL");
      }
      
      public static function get CHARACTOR_BTN_WHISPER() : String
      {
         return LangUtil.get("CHARACTOR_BTN_WHISPER");
      }
      
      public static function get PETSTRONGTAB_STRONG_NAMES() : Array
      {
         return [PETSTRONGTAB_STRONG_NAMES_1,PETSTRONGTAB_STRONG_NAMES_2,PETSTRONGTAB_STRONG_NAMES_3,PETSTRONGTAB_STRONG_NAMES_4,PETSTRONGTAB_STRONG_NAMES_5,PETSTRONGTAB_STRONG_NAMES_6];
      }
      
      public static function get CHAT_TIP_SEND_TOO_FAST_1() : String
      {
         return LangUtil.get("CHAT_TIP_SEND_TOO_FAST_1");
      }
      
      public static function get EQUIPMENT_JUMP() : String
      {
         return LangUtil.get("EQUIPMENT_JUMP");
      }
      
      public static function get GONGGAO_MOQIAN_LINGQU() : String
      {
         return LangUtil.get("GONGGAO_MOQIAN_LINGQU");
      }
      
      public static function get DATA_BTNTEXT_10() : String
      {
         return LangUtil.get("DATA_BTNTEXT_10");
      }
      
      public static function get DATA_BTNTEXT_11() : String
      {
         return LangUtil.get("DATA_BTNTEXT_11");
      }
      
      public static function get DATA_BTNTEXT_12() : String
      {
         return LangUtil.get("DATA_BTNTEXT_12");
      }
      
      public static function get WASH_POINT_CONFIRM_TIP() : String
      {
         return LangUtil.get("WASH_POINT_CONFIRM_TIP");
      }
      
      public static function get DATA_BTNTEXT_14() : String
      {
         return LangUtil.get("DATA_BTNTEXT_14");
      }
      
      public static function get PRIZE_BTN() : String
      {
         return LangUtil.get("PRIZE_BTN");
      }
      
      public static function get DATA_BTNTEXT_16() : String
      {
         return LangUtil.get("DATA_BTNTEXT_16");
      }
      
      public static function get DATA_BTNTEXT_13() : String
      {
         return LangUtil.get("DATA_BTNTEXT_13");
      }
      
      public static function get KEYBOARD_SHORTCUT_KEY_ACTION_MUSIC_SWITCH() : String
      {
         return LangUtil.get("KEYBOARD_SHORTCUT_KEY_ACTION_MUSIC_SWITCH");
      }
      
      public static function get FAMILLY_GONGXIAN_WINDOW_NAME() : String
      {
         return LangUtil.get("FAMILLY_GONGXIAN_WINDOW_NAME");
      }
      
      public static function get MENU_PRACTISE_BTN_TIP_TEXT_1() : String
      {
         return LangUtil.get("MENU_PRACTISE_BTN_TIP_TEXT_1");
      }
      
      public static function get MENU_PRACTISE_BTN_TIP_TEXT_2() : String
      {
         return LangUtil.get("MENU_PRACTISE_BTN_TIP_TEXT_2");
      }
      
      public static function get MENU_PRACTISE_BTN_TIP_TEXT_3() : String
      {
         return LangUtil.get("MENU_PRACTISE_BTN_TIP_TEXT_3");
      }
      
      public static function get EQUIPMENT_INC_MAGIC_ACCURACY() : String
      {
         return LangUtil.get("EQUIPMENT_INC_MAGIC_ACCURACY");
      }
      
      public static function get DATA_BTNTEXT_15() : String
      {
         return LangUtil.get("DATA_BTNTEXT_15");
      }
      
      public static function get COMMON_MY() : String
      {
         return LangUtil.get("COMMON_MY");
      }
      
      public static function get THROUGH_SHOULIJIAN_WINDOW_ITEM() : String
      {
         return LangUtil.get("THROUGH_SHOULIJIAN_WINDOW_ITEM");
      }
      
      public static function get MENU_PRACTISE_BTN_TIP_TEXT_4() : String
      {
         return LangUtil.get("MENU_PRACTISE_BTN_TIP_TEXT_4");
      }
      
      public static function get DEFFOR_DESINATION_WEIHUO_CHENGJIU() : String
      {
         return LangUtil.get("DEFFOR_DESINATION_WEIHUO_CHENGJIU");
      }
      
      public static function get SKILL_TYPE() : String
      {
         return LangUtil.get("SKILL_TYPE");
      }
      
      public static function get TRADE_QU_XIAO_BEN_CI_JIAO_YI() : String
      {
         return LangUtil.get("TRADE_QU_XIAO_BEN_CI_JIAO_YI");
      }
      
      public static function get MTOOTIP_PLUS_ARRT() : String
      {
         return LangUtil.get("MTOOTIP_PLUS_ARRT");
      }
      
      public static function get COMMON_JIN_JIE_FAIL_PRPMPT() : String
      {
         return LangUtil.get("COMMON_JIN_JIE_FAIL_PRPMPT");
      }
      
      public static function get COMMON_INTERMEDIATE_LEAGUER() : String
      {
         return LangUtil.get("COMMON_INTERMEDIATE_LEAGUER");
      }
      
      public static function get ZHANWU_JIANGLI() : String
      {
         return LangUtil.get("ZHANWU_JIANGLI");
      }
      
      public static function get CHAR_SECOND_ATTR_ATTACK() : String
      {
         return LangUtil.get("CHAR_SECOND_ATTR_ATTACK");
      }
      
      public static function get GATEINFO_DIFFICUTY() : String
      {
         return LangUtil.get("GATEINFO_DIFFICUTY");
      }
      
      public static function get PRIZE_LOGIN_COTENT_LABEL() : String
      {
         return LangUtil.get("PRIZE_LOGIN_COTENT_LABEL");
      }
      
      public static function get FAMILLY_MANAGER_SHENQING_RUZU() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_SHENQING_RUZU");
      }
      
      public static function get QUEST_TRACKER_ITME_RENDERER_HUIFU_RENWU() : String
      {
         return LangUtil.get("QUEST_TRACKER_ITME_RENDERER_HUIFU_RENWU");
      }
      
      public static function get THROUGHALLMAI_WINDOW_TITLE_2() : String
      {
         return LangUtil.get("THROUGHALLMAI_WINDOW_TITLE_2");
      }
      
      public static function get STAGE_UP_LOAGING_NAME() : String
      {
         return LangUtil.get("STAGE_UP_LOAGING_NAME");
      }
      
      public static function get PLAYER_SHOP_SALEALL_COIN() : String
      {
         return LangUtil.get("PLAYER_SHOP_SALEALL_COIN");
      }
      
      public static function get ACTIVITY_ORDER_NUMBER() : String
      {
         return LangUtil.get("ACTIVITY_ORDER_NUMBER");
      }
      
      public static function get SYSTEM_CONFIG_CLOSE_MAP_MUSIC() : String
      {
         return LangUtil.get("SYSTEM_CONFIG_CLOSE_MAP_MUSIC");
      }
      
      public static function get KEYBOARD_SHORTCUT_KEY_EQUIP() : String
      {
         return LangUtil.get("KEYBOARD_SHORTCUT_KEY_EQUIP");
      }
      
      public static function get COMMON_OK() : String
      {
         return LangUtil.get("COMMON_OK");
      }
      
      public static function get PET_PROP_STRS_2() : String
      {
         return LangUtil.get("PET_PROP_STRS_2");
      }
      
      public static function get PET_PROP_STRS_3() : String
      {
         return LangUtil.get("PET_PROP_STRS_3");
      }
      
      public static function get PET_PROP_STRS_4() : String
      {
         return LangUtil.get("PET_PROP_STRS_4");
      }
      
      public static function get PET_PROP_STRS_5() : String
      {
         return LangUtil.get("PET_PROP_STRS_5");
      }
      
      public static function get OPEN_DEFRAY_GIFT() : String
      {
         return LangUtil.get("OPEN_DEFRAY_GIFT");
      }
      
      public static function get SYSTEM_CONFIG_FORBID_ADD_FRIEND_TIP() : String
      {
         return LangUtil.get("SYSTEM_CONFIG_FORBID_ADD_FRIEND_TIP");
      }
      
      public static function get POPUP_PRIVATE() : String
      {
         return LangUtil.get("POPUP_PRIVATE");
      }
      
      public static function get PEISKILLITEMRENDERER_ZHU_DONG_SKILL() : String
      {
         return LangUtil.get("PEISKILLITEMRENDERER_ZHU_DONG_SKILL");
      }
      
      public static function get PRIZE_ACTIVITY_PANEL_HUODONG_LEIJI_TIME() : String
      {
         return LangUtil.get("PRIZE_ACTIVITY_PANEL_HUODONG_LEIJI_TIME");
      }
      
      public static function get MP_DRUG() : String
      {
         return LangUtil.get("MP_DRUG");
      }
      
      public static function get PET_PROP_STRS_7() : String
      {
         return LangUtil.get("PET_PROP_STRS_7");
      }
      
      public static function get PET_PROP_STRS_8() : String
      {
         return LangUtil.get("PET_PROP_STRS_8");
      }
      
      public static function get PET_PROP_STRS_1() : String
      {
         return LangUtil.get("PET_PROP_STRS_1");
      }
      
      public static function get SORRY_SHUANGXIU() : String
      {
         return LangUtil.get("SORRY_SHUANGXIU");
      }
      
      public static function get SYSTEM_CONFIG_FORBID_TRADE_INVITE() : String
      {
         return LangUtil.get("SYSTEM_CONFIG_FORBID_TRADE_INVITE");
      }
      
      public static function get CHARACTOR_HP_TIP() : String
      {
         return LangUtil.get("CHARACTOR_HP_TIP");
      }
      
      public static function get SORRY_DEFICIENCY_COIN() : String
      {
         return LangUtil.get("SORRY_DEFICIENCY_COIN");
      }
      
      public static function get FRIEND_INVITE_YOU_TIP() : String
      {
         return LangUtil.get("FRIEND_INVITE_YOU_TIP");
      }
      
      public static function get DEFFOR_DESINATION_HIDE() : String
      {
         return LangUtil.get("DEFFOR_DESINATION_HIDE");
      }
      
      public static function get GONGGAO_LINGQU() : String
      {
         return LangUtil.get("GONGGAO_LINGQU");
      }
      
      public static function get PET_PROP_STRS_6() : String
      {
         return LangUtil.get("PET_PROP_STRS_6");
      }
      
      public static function get FAMILLY_MEMBERS_JIESANK() : String
      {
         return LangUtil.get("FAMILLY_MEMBERS_JIESANK");
      }
      
      public static function get RANK_LIST_RANK_NAME() : String
      {
         return LangUtil.get("RANK_LIST_RANK_NAME");
      }
      
      public static function get CHAR_OK_POINT_TIP() : String
      {
         return LangUtil.get("CHAR_OK_POINT_TIP");
      }
      
      public static function get CHONG_MAI_WINDOW_BUNENG_TIAOJI() : String
      {
         return LangUtil.get("CHONG_MAI_WINDOW_BUNENG_TIAOJI");
      }
      
      public static function get MENU_PEIDAI() : String
      {
         return LangUtil.get("MENU_PEIDAI");
      }
      
      public static function get CHAR_GGAIN_EXP() : String
      {
         return LangUtil.get("CHAR_GGAIN_EXP");
      }
      
      public static function get SHOU_LI_JIAN_TISHENG_WINDOW_BUXUYAO_TISHENG() : String
      {
         return LangUtil.get("SHOU_LI_JIAN_TISHENG_WINDOW_BUXUYAO_TISHENG");
      }
      
      public static function get GUAJI_AUTO_ZHANYI_LABEL() : String
      {
         return LangUtil.get("GUAJI_AUTO_ZHANYI_LABEL");
      }
      
      public static function get PEISKILLITEMRENDERER_TUIJIAN_FUSHEN_PET_STUDY() : String
      {
         return LangUtil.get("PEISKILLITEMRENDERER_TUIJIAN_FUSHEN_PET_STUDY");
      }
      
      public static function get EQUIP_UPGRADE_TAB_NAMES() : Array
      {
         return [EQUIP_UPGRADE_TAB_NAMES_1];
      }
      
      public static function get MTOOTIP_STRENGH() : String
      {
         return LangUtil.get("MTOOTIP_STRENGH");
      }
      
      public static function get THROUGH_SHOULIJIAN_WINDOW_MONEY() : String
      {
         return LangUtil.get("THROUGH_SHOULIJIAN_WINDOW_MONEY");
      }
      
      public static function get CHAT_SYSTEM() : String
      {
         return LangUtil.get("CHAT_SYSTEM");
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_11_1() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_11_1");
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_11_2() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_11_2");
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_11_3() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_11_3");
      }
      
      public static function get PET() : String
      {
         return LangUtil.get("PET");
      }
      
      public static function get QUEST_UNACCEPT_QUEST() : String
      {
         return LangUtil.get("QUEST_UNACCEPT_QUEST");
      }
      
      public static function get WEI_KAI_TONG() : String
      {
         return LangUtil.get("WEI_KAI_TONG");
      }
      
      public static function get PETSTUDYWINDOW_JIN_JIE_TAB() : String
      {
         return LangUtil.get("PETSTUDYWINDOW_JIN_JIE_TAB");
      }
      
      public static function get CHARACTOR_HP() : String
      {
         return LangUtil.get("CHARACTOR_HP");
      }
      
      public static function get KEYBOARD_SHORTCUT_KEY_CHENG_JIU() : String
      {
         return LangUtil.get("KEYBOARD_SHORTCUT_KEY_CHENG_JIU");
      }
      
      public static function get FORUM() : String
      {
         return LangUtil.get("FORUM");
      }
      
      public static function get CHAR_MINUS_POINT_TIP() : String
      {
         return LangUtil.get("CHAR_MINUS_POINT_TIP");
      }
      
      public static function get COPY_NAME() : String
      {
         return LangUtil.get("COPY_NAME");
      }
      
      public static function get SHOULIJIAN_PANEL_ATTACK_DISTANCE() : String
      {
         return LangUtil.get("SHOULIJIAN_PANEL_ATTACK_DISTANCE");
      }
      
      public static function get XINFA_WINDOW_TITLE() : String
      {
         return LangUtil.get("XINFA_WINDOW_TITLE");
      }
      
      public static function get PETLAYERTAB_CHENCK_BOX_NAME_1() : String
      {
         return LangUtil.get("PETLAYERTAB_CHENCK_BOX_NAME_1");
      }
      
      public static function get COPY_CELL_TROOP() : String
      {
         return LangUtil.get("COPY_CELL_TROOP");
      }
      
      public static function get ITEM_FIT_JOB() : String
      {
         return LangUtil.get("ITEM_FIT_JOB");
      }
      
      public static function get EQUIP_STRENGTH_DESC_TEMPLATE_6_3() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_DESC_TEMPLATE_6_3");
      }
      
      public static function get PETLAYERTAB_CHENCK_BOX_NAME_2() : String
      {
         return LangUtil.get("PETLAYERTAB_CHENCK_BOX_NAME_2");
      }
      
      public static function get GUILD_REGALIA_TIP_CONFIRM() : String
      {
         return LangUtil.get("GUILD_REGALIA_TIP_CONFIRM");
      }
      
      public static function get EQUIP_STRENGTH_DESC_TEMPLATE_6_1() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_DESC_TEMPLATE_6_1");
      }
      
      public static function get SKILL_TOOLTIP_CUR_FLOOR() : String
      {
         return LangUtil.get("SKILL_TOOLTIP_CUR_FLOOR");
      }
      
      public static function get FAMILLY_FLAG_WINDOW_LEVEL() : String
      {
         return LangUtil.get("FAMILLY_FLAG_WINDOW_LEVEL");
      }
      
      public static function get STALL_UPSHELF_WINDOW_COUNT() : String
      {
         return LangUtil.get("STALL_UPSHELF_WINDOW_COUNT");
      }
      
      public static function get SHOW_COWRY() : String
      {
         return LangUtil.get("SHOW_COWRY");
      }
      
      public static function get DIANJUAN() : String
      {
         return LangUtil.get("DIANJUAN");
      }
      
      public static function get EQUIP_STRENGTH_DESC_TEMPLATE_6_2() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_DESC_TEMPLATE_6_2");
      }
      
      public static function get COMMON_UNOPEN() : String
      {
         return LangUtil.get("COMMON_UNOPEN");
      }
      
      public static function get FAMILLY_LIST_WINDOW_LEVEL() : String
      {
         return LangUtil.get("FAMILLY_LIST_WINDOW_LEVEL");
      }
      
      public static function get PETWINDOW_FUSHEN_BTN_NAME() : String
      {
         return LangUtil.get("PETWINDOW_FUSHEN_BTN_NAME");
      }
      
      public static function get SKILL_DRAG_TIP() : String
      {
         return LangUtil.get("SKILL_DRAG_TIP");
      }
      
      public static function get DEFFOR_DESINATION_USE() : String
      {
         return LangUtil.get("DEFFOR_DESINATION_USE");
      }
      
      public static function get CHOICE_LIBAO_ICON() : String
      {
         return LangUtil.get("CHOICE_LIBAO_ICON");
      }
      
      public static function get GUAJI_EAT_DRUG_SETTING() : String
      {
         return LangUtil.get("GUAJI_EAT_DRUG_SETTING");
      }
      
      public static function get XIUXING_VIEW_BAR_TIP() : String
      {
         return LangUtil.get("XIUXING_VIEW_BAR_TIP");
      }
      
      public static function get MENU_FADAOLIAOTIANKUANG() : String
      {
         return LangUtil.get("MENU_FADAOLIAOTIANKUANG");
      }
      
      public static function get FAMILLY_MANAGER_WU() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_WU");
      }
      
      public static function get PETWINDOW_LINGQIAOQIANLI() : String
      {
         return LangUtil.get("PETWINDOW_LINGQIAOQIANLI");
      }
      
      public static function get PRIZE_TIME_LABEL() : String
      {
         return LangUtil.get("PRIZE_TIME_LABEL");
      }
      
      public static function get PROM_XINFA_GET() : String
      {
         return LangUtil.get("PROM_XINFA_GET");
      }
      
      public static function get REMITCOPY_COUNTDOWN_TIMER() : String
      {
         return LangUtil.get("REMITCOPY_COUNTDOWN_TIMER");
      }
      
      public static function get FAMILLY_GONGXIAN_WINDOW_GONGXIAN_CUNLIANG() : String
      {
         return LangUtil.get("FAMILLY_GONGXIAN_WINDOW_GONGXIAN_CUNLIANG");
      }
      
      public static function get FAMILLY_FLAG_WINDOW_SELECT_FLAG() : String
      {
         return LangUtil.get("FAMILLY_FLAG_WINDOW_SELECT_FLAG");
      }
      
      public static function get WANG_BOSS_INSTRUCTION() : String
      {
         return LangUtil.get("WANG_BOSS_INSTRUCTION");
      }
      
      public static function get DEFFOR_DESINATION_DEFFOR_WIN_COUNT() : String
      {
         return LangUtil.get("DEFFOR_DESINATION_DEFFOR_WIN_COUNT");
      }
      
      public static function get EQUIPMENT_STRENGTH_RATIO() : String
      {
         return LangUtil.get("EQUIPMENT_STRENGTH_RATIO");
      }
      
      public static function get ACTIVITY_COPY_LIST_HEADER_TITLE_1() : String
      {
         return LangUtil.get("ACTIVITY_COPY_LIST_HEADER_TITLE_1");
      }
      
      public static function get ACTIVITY_COPY_LIST_HEADER_TITLE_2() : String
      {
         return LangUtil.get("ACTIVITY_COPY_LIST_HEADER_TITLE_2");
      }
      
      public static function get ACTIVITY_COPY_LIST_HEADER_TITLE_3() : String
      {
         return LangUtil.get("ACTIVITY_COPY_LIST_HEADER_TITLE_3");
      }
      
      public static function get ACTIVITY_COPY_LIST_HEADER_TITLE_4() : String
      {
         return LangUtil.get("ACTIVITY_COPY_LIST_HEADER_TITLE_4");
      }
      
      public static function get ACTIVITY_COPY_LIST_HEADER_TITLE_5() : String
      {
         return LangUtil.get("ACTIVITY_COPY_LIST_HEADER_TITLE_5");
      }
      
      public static function get KEYBOARD_SHORTCUT_KEY_PET() : String
      {
         return LangUtil.get("KEYBOARD_SHORTCUT_KEY_PET");
      }
      
      public static function get PK_MODE() : String
      {
         return LangUtil.get("PK_MODE");
      }
      
      public static function get KEYBOARD_SHORTCUT_KEY_QUEST() : String
      {
         return LangUtil.get("KEYBOARD_SHORTCUT_KEY_QUEST");
      }
      
      public static function get PRIZE_GET() : String
      {
         return LangUtil.get("PRIZE_GET");
      }
      
      public static function get EQUIP_STRENGTH_DESC_TEMPLATE_0() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_DESC_TEMPLATE_0");
      }
      
      public static function get EQUIP_STRENGTH_DESC_TEMPLATE_1() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_DESC_TEMPLATE_1");
      }
      
      public static function get EQUIP_STRENGTH_DESC_TEMPLATE_2() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_DESC_TEMPLATE_2");
      }
      
      public static function get EQUIP_STRENGTH_DESC_TEMPLATE_3() : Array
      {
         return [EQUIP_STRENGTH_DESC_TEMPLATE_3_1,EQUIP_STRENGTH_DESC_TEMPLATE_3_2,EQUIP_STRENGTH_DESC_TEMPLATE_3_3];
      }
      
      public static function get EQUIP_STRENGTH_DESC_TEMPLATE_4() : Array
      {
         return [EQUIP_STRENGTH_DESC_TEMPLATE_4_1,EQUIP_STRENGTH_DESC_TEMPLATE_4_2,EQUIP_STRENGTH_DESC_TEMPLATE_4_3];
      }
      
      public static function get EQUIP_STRENGTH_DESC_TEMPLATE_5() : Array
      {
         return [EQUIP_STRENGTH_DESC_TEMPLATE_5_1,EQUIP_STRENGTH_DESC_TEMPLATE_5_2,EQUIP_STRENGTH_DESC_TEMPLATE_5_3];
      }
      
      public static function get EQUIP_STRENGTH_DESC_TEMPLATE_6() : Array
      {
         return [EQUIP_STRENGTH_DESC_TEMPLATE_6_1,EQUIP_STRENGTH_DESC_TEMPLATE_6_2,EQUIP_STRENGTH_DESC_TEMPLATE_6_3];
      }
      
      public static function get EQUIP_STRENGTH_DESC_TEMPLATE_7() : Array
      {
         return [EQUIP_STRENGTH_DESC_TEMPLATE_7_1,EQUIP_STRENGTH_DESC_TEMPLATE_7_2,EQUIP_STRENGTH_DESC_TEMPLATE_7_3,EQUIP_STRENGTH_DESC_TEMPLATE_7_4];
      }
      
      public static function get TRADK_MONEY() : String
      {
         return LangUtil.get("TRADK_MONEY");
      }
      
      public static function get COPY_EXIT_PRM() : String
      {
         return LangUtil.get("COPY_EXIT_PRM");
      }
      
      public static function get SHOULIJIAN_PANEL_RATIO() : String
      {
         return LangUtil.get("SHOULIJIAN_PANEL_RATIO");
      }
      
      public static function get EQUIP_STONE_CARRY_WINDOW_TITLE() : String
      {
         return LangUtil.get("EQUIP_STONE_CARRY_WINDOW_TITLE");
      }
      
      public static function get ITMEWINDOW2_WANT() : String
      {
         return LangUtil.get("ITMEWINDOW2_WANT");
      }
      
      public static function get THROUGHALLMAI_WINDOW_HUN_LABEL_2() : String
      {
         return LangUtil.get("THROUGHALLMAI_WINDOW_HUN_LABEL_2");
      }
      
      public static function get GUAJI_PROFESSION_COMBOX_STRS() : Array
      {
         return [GUAJI_PROFESSION_COMBOX_STRS_1,JOB_FIRE_NAME,JOB_WATER_NAME,JOB_LIGHTING_NAME,JOB_WIND_NAME];
      }
      
      public static function get CHANNEL_FUBENZHONG() : String
      {
         return LangUtil.get("CHANNEL_FUBENZHONG");
      }
      
      public static function get MENU_YIDONG() : String
      {
         return LangUtil.get("MENU_YIDONG");
      }
      
      public static function get GATEINFO_B() : String
      {
         return LangUtil.get("GATEINFO_B");
      }
      
      public static function get PERSONAL_SHOP_SELL_RES() : String
      {
         return LangUtil.get("PERSONAL_SHOP_SELL_RES");
      }
      
      public static function get FRIEND_DA_TAN() : String
      {
         return LangUtil.get("FRIEND_DA_TAN");
      }
      
      public static function get CHARACTOR_BTN_TRADE() : String
      {
         return LangUtil.get("CHARACTOR_BTN_TRADE");
      }
      
      public static function get GUAJI_START_LABEL() : String
      {
         return LangUtil.get("GUAJI_START_LABEL");
      }
      
      public static function get GUAJI_CHONGWU_AUTO_SKILL_LABEL() : String
      {
         return LangUtil.get("GUAJI_CHONGWU_AUTO_SKILL_LABEL");
      }
      
      public static function get EQUIPMENT_INCSTR() : String
      {
         return LangUtil.get("EQUIPMENT_INCSTR");
      }
      
      public static function get PRIZE_VIEW_GIFT_TIME_DESC() : String
      {
         return LangUtil.get("PRIZE_VIEW_GIFT_TIME_DESC");
      }
      
      public static function get CHAR_SECOND_ATTR_AVOID() : String
      {
         return LangUtil.get("CHAR_SECOND_ATTR_AVOID");
      }
      
      public static function get GATEINFO_A() : String
      {
         return LangUtil.get("GATEINFO_A");
      }
      
      public static function get WASH_POINT_TIP_XI_SUI_DAN_SHORTAGE() : String
      {
         return LangUtil.get("WASH_POINT_TIP_XI_SUI_DAN_SHORTAGE");
      }
      
      public static function get QUEST_CURRENT_MINIMUN() : String
      {
         return LangUtil.get("QUEST_CURRENT_MINIMUN");
      }
      
      public static function get GATEINFO_S() : String
      {
         return LangUtil.get("GATEINFO_S");
      }
      
      public static function get THROUGHALLMAI_WINDOW_HUN_LABEL_3() : String
      {
         return LangUtil.get("THROUGHALLMAI_WINDOW_HUN_LABEL_3");
      }
      
      public static function get GONGGAO_PROMPT() : String
      {
         return LangUtil.get("GONGGAO_PROMPT");
      }
      
      public static function get SMALL_MAP_PRIZE_BTN_TIP() : String
      {
         return LangUtil.get("SMALL_MAP_PRIZE_BTN_TIP");
      }
      
      public static function get FAMILLY_LIST_WINDOW_JOIN_JIAZU() : String
      {
         return LangUtil.get("FAMILLY_LIST_WINDOW_JOIN_JIAZU");
      }
      
      public static function get PERSONAL_SHOP_50_PERCENTAGE() : String
      {
         return LangUtil.get("PERSONAL_SHOP_50_PERCENTAGE");
      }
      
      public static function get GATEINFO_C() : String
      {
         return LangUtil.get("GATEINFO_C");
      }
      
      public static function get ACTIVITY_COPY_OPTIONS_1() : String
      {
         return LangUtil.get("ACTIVITY_COPY_OPTIONS_1");
      }
      
      public static function get ACTIVITY_COPY_OPTIONS_2() : String
      {
         return LangUtil.get("ACTIVITY_COPY_OPTIONS_2");
      }
      
      public static function get ACTIVITY_COPY_OPTIONS_3() : String
      {
         return LangUtil.get("ACTIVITY_COPY_OPTIONS_3");
      }
      
      public static function get JINGMAI_PANE1_SAY() : String
      {
         return LangUtil.get("JINGMAI_PANE1_SAY");
      }
      
      public static function get GOU_YU_COMPOSITE_NAME() : String
      {
         return LangUtil.get("GOU_YU_COMPOSITE_NAME");
      }
      
      public static function get EQUIP_UPGRADE_TAB_NAMES_1() : String
      {
         return LangUtil.get("EQUIP_UPGRADE_TAB_NAMES_1");
      }
      
      public static function get REMITCOPY_FAIL_COMEIN_COPY_() : String
      {
         return LangUtil.get("REMITCOPY_FAIL_COMEIN_COPY_");
      }
      
      public static function get SYSTEM_CONFIG_HIDE_OTHER_CHAR_PIC() : String
      {
         return LangUtil.get("SYSTEM_CONFIG_HIDE_OTHER_CHAR_PIC");
      }
      
      public static function get FRIEND_TAB_LAST() : String
      {
         return LangUtil.get("FRIEND_TAB_LAST");
      }
      
      public static function get CHARACTOR_MP() : String
      {
         return LangUtil.get("CHARACTOR_MP");
      }
      
      public static function get FRIEND_LIST() : String
      {
         return LangUtil.get("FRIEND_LIST");
      }
      
      public static function get NAME_PROMPT() : String
      {
         return LangUtil.get("NAME_PROMPT");
      }
      
      public static function get FAMILLY_CREATE_NAME_LENGTH_TIP() : String
      {
         return LangUtil.get("FAMILLY_CREATE_NAME_LENGTH_TIP");
      }
      
      public static function get THROUGH_SHOULIJIAN_WINDOW_BENCI_CHENGGONGLV() : String
      {
         return LangUtil.get("THROUGH_SHOULIJIAN_WINDOW_BENCI_CHENGGONGLV");
      }
      
      public static function get DIALOG_BTN_STOP_DIALOG() : String
      {
         return LangUtil.get("DIALOG_BTN_STOP_DIALOG");
      }
      
      public static function get STALL_UPSHELF_WINDOW_TITEL() : String
      {
         return LangUtil.get("STALL_UPSHELF_WINDOW_TITEL");
      }
      
      public static function get CHAR_FIRST_ATTR_DEXTERITY() : String
      {
         return LangUtil.get("CHAR_FIRST_ATTR_DEXTERITY");
      }
      
      public static function get FAMILLY_MEMBERS_TUICHU() : String
      {
         return LangUtil.get("FAMILLY_MEMBERS_TUICHU");
      }
      
      public static function get FAMILLY_FLAG_WINDOW_INSERT_FLAG() : String
      {
         return LangUtil.get("FAMILLY_FLAG_WINDOW_INSERT_FLAG");
      }
      
      public static function get YU_LIAN_GOU_YU_COMPOSITE_DESCS_1() : String
      {
         return LangUtil.get("YU_LIAN_GOU_YU_COMPOSITE_DESCS_1");
      }
      
      public static function get YU_LIAN_GOU_YU_COMPOSITE_DESCS_2() : String
      {
         return LangUtil.get("YU_LIAN_GOU_YU_COMPOSITE_DESCS_2");
      }
      
      public static function get PLAYER_SHOP_REVENUE_COIN() : String
      {
         return LangUtil.get("PLAYER_SHOP_REVENUE_COIN");
      }
      
      public static function get FAMILLY_LIST_WINDOW_FAMILLY_ALL() : String
      {
         return LangUtil.get("FAMILLY_LIST_WINDOW_FAMILLY_ALL");
      }
      
      public static function get PETWINDOW_FANGSHENG_TIP() : String
      {
         return LangUtil.get("PETWINDOW_FANGSHENG_TIP");
      }
      
      public static function get REMITMAP_WINDOW_FADRM_LEVEL() : String
      {
         return LangUtil.get("REMITMAP_WINDOW_FADRM_LEVEL");
      }
      
      public static function get PETSTRONGTAB_STRONG_DESC_10() : String
      {
         return LangUtil.get("PETSTRONGTAB_STRONG_DESC_10");
      }
      
      public static function get YU_LIAN_GOU_YU_COMPOSITE_DESCS_3() : String
      {
         return LangUtil.get("YU_LIAN_GOU_YU_COMPOSITE_DESCS_3");
      }
      
      public static function get PETSTRONGTAB_STRONG_DESC_12() : String
      {
         return LangUtil.get("PETSTRONGTAB_STRONG_DESC_12");
      }
      
      public static function get PETSTRONGTAB_STRONG_DESC_13() : String
      {
         return LangUtil.get("PETSTRONGTAB_STRONG_DESC_13");
      }
      
      public static function get BUY_AND_SALE_SINGLE_PRICE() : String
      {
         return LangUtil.get("BUY_AND_SALE_SINGLE_PRICE");
      }
      
      public static function get COMMON_ALTER_FONT() : String
      {
         return LangUtil.get("COMMON_ALTER_FONT");
      }
      
      public static function get PETSTRONGTAB_STRONG_DESC_11() : String
      {
         return LangUtil.get("PETSTRONGTAB_STRONG_DESC_11");
      }
      
      public static function get GAME_LOADING() : String
      {
         return LangUtil.get("GAME_LOADING");
      }
      
      public static function get EQUIP_STONE_DROP_ITEM_BTN_NAMES_1() : String
      {
         return LangUtil.get("EQUIP_STONE_DROP_ITEM_BTN_NAMES_1");
      }
      
      public static function get EQUIP_STONE_DROP_ITEM_BTN_NAMES_2() : String
      {
         return LangUtil.get("EQUIP_STONE_DROP_ITEM_BTN_NAMES_2");
      }
      
      public static function get REMITMAP_WINDOW_BOSS_NAME() : String
      {
         return LangUtil.get("REMITMAP_WINDOW_BOSS_NAME");
      }
      
      public static function get BUY_AND_SALE_ITEM_COUNT() : String
      {
         return LangUtil.get("BUY_AND_SALE_ITEM_COUNT");
      }
      
      public static function get FAMILLY_GONGXIAN_WINDOW_TITLE() : String
      {
         return LangUtil.get("FAMILLY_GONGXIAN_WINDOW_TITLE");
      }
      
      public static function get FAMILLY_MEMBERS_BANGZHU_SHEZHI() : String
      {
         return LangUtil.get("FAMILLY_MEMBERS_BANGZHU_SHEZHI");
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_7_1() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_7_1");
      }
      
      public static function get RESET_LOAGING_NAME() : String
      {
         return LangUtil.get("RESET_LOAGING_NAME");
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_7_3() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_7_3");
      }
      
      public static function get SHOU_LI_JIAN_TISHENG_WINDOW_KAISHI_TISU() : String
      {
         return LangUtil.get("SHOU_LI_JIAN_TISHENG_WINDOW_KAISHI_TISU");
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_7_2() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_7_2");
      }
      
      public static function get GUWAN_SHOUJI_XUYAO_KAPIAN() : String
      {
         return LangUtil.get("GUWAN_SHOUJI_XUYAO_KAPIAN");
      }
      
      public static function get PERSONAL_SHOP_PRICE() : String
      {
         return LangUtil.get("PERSONAL_SHOP_PRICE");
      }
      
      public static function get EQUIPMENT_EQUIP_A() : String
      {
         return LangUtil.get("EQUIPMENT_EQUIP_A");
      }
      
      public static function get EQUIPMENT_EQUIP_B() : String
      {
         return LangUtil.get("EQUIPMENT_EQUIP_B");
      }
      
      public static function get EQUIPMENT_EQUIP_C() : String
      {
         return LangUtil.get("EQUIPMENT_EQUIP_C");
      }
      
      public static function get EQUIPMENT_EQUIP_D() : String
      {
         return LangUtil.get("EQUIPMENT_EQUIP_D");
      }
      
      public static function get EQUIPMENT_EQUIP_E() : String
      {
         return LangUtil.get("EQUIPMENT_EQUIP_E");
      }
      
      public static function get EQUIPMENT_EQUIP_F() : String
      {
         return LangUtil.get("EQUIPMENT_EQUIP_F");
      }
      
      public static function get EQUIPMENT_EQUIP_G() : String
      {
         return LangUtil.get("EQUIPMENT_EQUIP_G");
      }
      
      public static function get EQUIPMENT_EQUIP_H() : String
      {
         return LangUtil.get("EQUIPMENT_EQUIP_H");
      }
      
      public static function get EQUIPMENT_EQUIP_I() : String
      {
         return LangUtil.get("EQUIPMENT_EQUIP_I");
      }
      
      public static function get EQUIPMENT_EQUIP_J() : String
      {
         return LangUtil.get("EQUIPMENT_EQUIP_J");
      }
      
      public static function get EQUIPMENT_EQUIP_K() : String
      {
         return LangUtil.get("EQUIPMENT_EQUIP_K");
      }
      
      public static function get EQUIPMENT_EQUIP_L() : String
      {
         return LangUtil.get("EQUIPMENT_EQUIP_L");
      }
      
      public static function get EQUIPMENT_WEAPON() : String
      {
         return LangUtil.get("EQUIPMENT_WEAPON");
      }
      
      public static function get STALL_LIST_WINDOW_IS_ITEM_NAME() : String
      {
         return LangUtil.get("STALL_LIST_WINDOW_IS_ITEM_NAME");
      }
      
      public static function get PROM_ITEM_GET() : String
      {
         return LangUtil.get("PROM_ITEM_GET");
      }
      
      public static function get SYSTEM_CONFIG_HIDE_TROOP_HP_PANE() : String
      {
         return LangUtil.get("SYSTEM_CONFIG_HIDE_TROOP_HP_PANE");
      }
      
      public static function get FAMILLY_FLAG_WINDOW_SELECT_MAP() : String
      {
         return LangUtil.get("FAMILLY_FLAG_WINDOW_SELECT_MAP");
      }
      
      public static function get YU_LIAN_GOU_YU_RESET_DESCS() : Array
      {
         return [YU_LIAN_GOU_YU_RESET_DESCS_1,YU_LIAN_GOU_YU_RESET_DESCS_2,YU_LIAN_GOU_YU_RESET_DESCS_3];
      }
      
      public static function get PETHANDLER_FUSHEN_PROMPT_1() : String
      {
         return LangUtil.get("PETHANDLER_FUSHEN_PROMPT_1");
      }
      
      public static function get PETHANDLER_FUSHEN_PROMPT_2() : String
      {
         return LangUtil.get("PETHANDLER_FUSHEN_PROMPT_2");
      }
      
      public static function get EQUIPMENT_SPEED() : String
      {
         return LangUtil.get("EQUIPMENT_SPEED");
      }
      
      public static function get BUY_AND_SALE_TOTAL_PRICE() : String
      {
         return LangUtil.get("BUY_AND_SALE_TOTAL_PRICE");
      }
      
      public static function get PETSTRONGTAB_STRONG_PET_STR() : String
      {
         return LangUtil.get("PETSTRONGTAB_STRONG_PET_STR");
      }
      
      public static function get FAMILLY_GONGXIAN_WINDOW_PAGE_COMPONENT() : String
      {
         return LangUtil.get("FAMILLY_GONGXIAN_WINDOW_PAGE_COMPONENT");
      }
      
      public static function get CHARACTOR_BSK() : String
      {
         return LangUtil.get("CHARACTOR_BSK");
      }
      
      public static function get KEYBOARD_OPERATE_BTNS_1() : String
      {
         return LangUtil.get("KEYBOARD_OPERATE_BTNS_1");
      }
      
      public static function get KEYBOARD_OPERATE_BTNS_2() : String
      {
         return LangUtil.get("KEYBOARD_OPERATE_BTNS_2");
      }
      
      public static function get KEYBOARD_OPERATE_BTNS_3() : String
      {
         return LangUtil.get("KEYBOARD_OPERATE_BTNS_3");
      }
      
      public static function get EQUIPMENT_INC_WEAPON_DEFENCE() : String
      {
         return LangUtil.get("EQUIPMENT_INC_WEAPON_DEFENCE");
      }
      
      public static function get SALE_WINDOW_TITLE() : String
      {
         return LangUtil.get("SALE_WINDOW_TITLE");
      }
      
      public static function get XIULI_FANGSHI() : String
      {
         return LangUtil.get("XIULI_FANGSHI");
      }
      
      public static function get FUBENLING_CENTER() : String
      {
         return LangUtil.get("FUBENLING_CENTER");
      }
      
      public static function get MENU_BANGDING() : String
      {
         return LangUtil.get("MENU_BANGDING");
      }
      
      public static function get KEYBOARD_OPERATE_BTNS_4() : String
      {
         return LangUtil.get("KEYBOARD_OPERATE_BTNS_4");
      }
      
      public static function get JINGMAI_SOURCE_HUN_KAI_MEN() : String
      {
         return LangUtil.get("JINGMAI_SOURCE_HUN_KAI_MEN");
      }
      
      public static function get FAMILLY_MEMBERS_TUICHU_JIAZU() : String
      {
         return LangUtil.get("FAMILLY_MEMBERS_TUICHU_JIAZU");
      }
      
      public static function get KEYBOARD_SHORTCUT_KEY_PRACTISE() : String
      {
         return LangUtil.get("KEYBOARD_SHORTCUT_KEY_PRACTISE");
      }
      
      public static function get PETHANDLER_FUSHEN_PROMPT_3() : String
      {
         return LangUtil.get("PETHANDLER_FUSHEN_PROMPT_3");
      }
      
      public static function get SYSTEM() : String
      {
         return LangUtil.get("SYSTEM");
      }
      
      public static function get SKILL_ATTACK_DISTANCE_1() : String
      {
         return LangUtil.get("SKILL_ATTACK_DISTANCE_1");
      }
      
      public static function get SKILL_ATTACK_DISTANCE_2() : String
      {
         return LangUtil.get("SKILL_ATTACK_DISTANCE_2");
      }
      
      public static function get SKILL_ATTACK_DISTANCE_3() : String
      {
         return LangUtil.get("SKILL_ATTACK_DISTANCE_3");
      }
      
      public static function get SKILL_ATTACK_DISTANCE_4() : String
      {
         return LangUtil.get("SKILL_ATTACK_DISTANCE_4");
      }
      
      public static function get SKILL_ATTACK_DISTANCE_5() : String
      {
         return LangUtil.get("SKILL_ATTACK_DISTANCE_5");
      }
      
      public static function get GUAJI_DRUG_COMBOX_STRS_1() : String
      {
         return LangUtil.get("GUAJI_DRUG_COMBOX_STRS_1");
      }
      
      public static function get GUAJI_DRUG_COMBOX_STRS_2() : String
      {
         return LangUtil.get("GUAJI_DRUG_COMBOX_STRS_2");
      }
      
      public static function get PETHANDLER_FUSHEN_PROMPT_4() : String
      {
         return LangUtil.get("PETHANDLER_FUSHEN_PROMPT_4");
      }
      
      public static function get ACTIVITY_START_TEXT() : String
      {
         return LangUtil.get("ACTIVITY_START_TEXT");
      }
      
      public static function get JINGMAI_SOURCE_JING_MEN_2() : String
      {
         return LangUtil.get("JINGMAI_SOURCE_JING_MEN_2");
      }
      
      public static function get JINGMAI_PANE1_PROP_ITEM() : String
      {
         return LangUtil.get("JINGMAI_PANE1_PROP_ITEM");
      }
      
      public static function get REMITMAP_WINDOW_WUFA_JINRU_MAP() : String
      {
         return LangUtil.get("REMITMAP_WINDOW_WUFA_JINRU_MAP");
      }
      
      public static function get SAMLLMAP_LOADING() : String
      {
         return LangUtil.get("SAMLLMAP_LOADING");
      }
      
      public static function get COPY_FINISH_WINDOW_HOURS() : String
      {
         return LangUtil.get("COPY_FINISH_WINDOW_HOURS");
      }
      
      public static function get SORRY_NULLITY_USERNAME() : String
      {
         return LangUtil.get("SORRY_NULLITY_USERNAME");
      }
      
      public static function get FAMILLY_GONGXIAN_WINDOW_GONGXIAN_MONEY() : String
      {
         return LangUtil.get("FAMILLY_GONGXIAN_WINDOW_GONGXIAN_MONEY");
      }
      
      public static function get SPLIT_WINDOW_TITLE() : String
      {
         return LangUtil.get("SPLIT_WINDOW_TITLE");
      }
      
      public static function get TROOP_OPTION1() : String
      {
         return LangUtil.get("TROOP_OPTION1");
      }
      
      public static function get TROOP_OPTION2() : String
      {
         return LangUtil.get("TROOP_OPTION2");
      }
      
      public static function get TROOP_OPTION3() : String
      {
         return LangUtil.get("TROOP_OPTION3");
      }
      
      public static function get LIANG_HAO() : String
      {
         return LangUtil.get("LIANG_HAO");
      }
      
      public static function get ZUGONGMONEY_WINDOW_SAY() : String
      {
         return LangUtil.get("ZUGONGMONEY_WINDOW_SAY");
      }
      
      public static function get OPEN_TASK() : String
      {
         return LangUtil.get("OPEN_TASK");
      }
      
      public static function get FAMILLY_MEMBERS_ADD_CHENGYUAN() : String
      {
         return LangUtil.get("FAMILLY_MEMBERS_ADD_CHENGYUAN");
      }
      
      public static function get BUY_WINDOW_TITLE() : String
      {
         return LangUtil.get("BUY_WINDOW_TITLE");
      }
      
      public static function get RIHUAN_HORTATION_MAX() : String
      {
         return LangUtil.get("RIHUAN_HORTATION_MAX");
      }
      
      public static function get TRADK_MONEY_TITLE() : String
      {
         return LangUtil.get("TRADK_MONEY_TITLE");
      }
      
      public static function get TRADE_LOCKED() : String
      {
         return LangUtil.get("TRADE_LOCKED");
      }
      
      public static function get PRIZE_LOGIN_DATE_LABEL() : String
      {
         return LangUtil.get("PRIZE_LOGIN_DATE_LABEL");
      }
      
      public static function get PRIZE_ACTIVITY_PANEL_NOTICE_1() : String
      {
         return LangUtil.get("PRIZE_ACTIVITY_PANEL_NOTICE_1");
      }
      
      public static function get THROUGH_SHOULIJIAN_NOTICE_1() : String
      {
         return LangUtil.get("THROUGH_SHOULIJIAN_NOTICE_1");
      }
      
      public static function get THROUGH_SHOULIJIAN_NOTICE_2() : String
      {
         return LangUtil.get("THROUGH_SHOULIJIAN_NOTICE_2");
      }
      
      public static function get CHAR_SECOND_ATTR_ATTACK_SPEED_TIP() : String
      {
         return LangUtil.get("CHAR_SECOND_ATTR_ATTACK_SPEED_TIP");
      }
      
      public static function get LINGQU_SHOUYI_EXPERIENCE() : String
      {
         return LangUtil.get("LINGQU_SHOUYI_EXPERIENCE");
      }
      
      public static function get SAVE_STORAGE_MONEY() : String
      {
         return LangUtil.get("SAVE_STORAGE_MONEY");
      }
      
      public static function get EQUIP_STONE_CARRY_WINDOW_ITEM_NAMES() : Array
      {
         return [EQUIP_STONE_CARRY_WINDOW_ITEM_NAMES_1,EQUIP_STONE_CARRY_WINDOW_ITEM_NAMES_2];
      }
      
      public static function get FAMILLY_WINDOW_LEVEL_ZONGHE() : String
      {
         return LangUtil.get("FAMILLY_WINDOW_LEVEL_ZONGHE");
      }
      
      public static function get FAMILLY_CREATE_EMBLEM_SHUOYMING() : String
      {
         return LangUtil.get("FAMILLY_CREATE_EMBLEM_SHUOYMING");
      }
      
      public static function get XIUXING_VIEW_BAR_COUNT_WHITE() : String
      {
         return LangUtil.get("XIUXING_VIEW_BAR_COUNT_WHITE");
      }
      
      public static function get PERSONAL_SHOP_18_PERCENTAGE() : String
      {
         return LangUtil.get("PERSONAL_SHOP_18_PERCENTAGE");
      }
      
      public static function get YU_LIAN_DROP_BUTTON_NAMES_1() : String
      {
         return LangUtil.get("YU_LIAN_DROP_BUTTON_NAMES_1");
      }
      
      public static function get CHANNEL_CHANGE() : String
      {
         return LangUtil.get("CHANNEL_CHANGE");
      }
      
      public static function get YU_LIAN_DROP_BUTTON_NAMES_3() : String
      {
         return LangUtil.get("YU_LIAN_DROP_BUTTON_NAMES_3");
      }
      
      public static function get EQUIPMENT_FACE() : String
      {
         return LangUtil.get("EQUIPMENT_FACE");
      }
      
      public static function get JINGMAI_SOURCE_KAI_MEN() : String
      {
         return LangUtil.get("JINGMAI_SOURCE_KAI_MEN");
      }
      
      public static function get COIN() : String
      {
         return LangUtil.get("COIN");
      }
      
      public static function get YU_LIAN_DROP_BUTTON_NAMES_2() : String
      {
         return LangUtil.get("YU_LIAN_DROP_BUTTON_NAMES_2");
      }
      
      public static function get REMITMAP_WINDOW_ZHANDOU_BUNENG_CHUANSONG() : String
      {
         return LangUtil.get("REMITMAP_WINDOW_ZHANDOU_BUNENG_CHUANSONG");
      }
      
      public static function get YU_LIAN_DROP_BUTTON_NAMES_4() : String
      {
         return LangUtil.get("YU_LIAN_DROP_BUTTON_NAMES_4");
      }
      
      public static function get PETWINDOW_PRICE() : String
      {
         return LangUtil.get("PETWINDOW_PRICE");
      }
      
      public static function get PETWINDOW_WU_XING() : String
      {
         return LangUtil.get("PETWINDOW_WU_XING");
      }
      
      public static function get FAMILLY_GONGXIAN_WINDOW_ZHIWU() : String
      {
         return LangUtil.get("FAMILLY_GONGXIAN_WINDOW_ZHIWU");
      }
      
      public static function get STALL_WINDOW_DOWN_SHELF_PET() : String
      {
         return LangUtil.get("STALL_WINDOW_DOWN_SHELF_PET");
      }
      
      public static function get TROOP_INPUT_MANIFESTO() : String
      {
         return LangUtil.get("TROOP_INPUT_MANIFESTO");
      }
      
      public static function get FAMILLY_MEMBERS_JIESAN_JIAZU_OK() : String
      {
         return LangUtil.get("FAMILLY_MEMBERS_JIESAN_JIAZU_OK");
      }
      
      public static function get THROUGH_SHOULIJIAN_TUPO() : String
      {
         return LangUtil.get("THROUGH_SHOULIJIAN_TUPO");
      }
      
      public static function get WANG_BOSS_TITLE() : String
      {
         return LangUtil.get("WANG_BOSS_TITLE");
      }
      
      public static function get SAME_MAP_WITH_NPC() : String
      {
         return LangUtil.get("SAME_MAP_WITH_NPC");
      }
      
      public static function get YAOQING_SHUANGXIU_WINDOW_TITLE() : String
      {
         return LangUtil.get("YAOQING_SHUANGXIU_WINDOW_TITLE");
      }
      
      public static function get NPC_SEACTH() : String
      {
         return LangUtil.get("NPC_SEACTH");
      }
      
      public static function get PRIZE_ACTIVITY_PANEL_LEIJI_CHONGZHI() : String
      {
         return LangUtil.get("PRIZE_ACTIVITY_PANEL_LEIJI_CHONGZHI");
      }
      
      public static function get GUWAN_SHOUJI_YITIJIAO() : String
      {
         return LangUtil.get("GUWAN_SHOUJI_YITIJIAO");
      }
      
      public static function get PROM_ITEM_LOST() : String
      {
         return LangUtil.get("PROM_ITEM_LOST");
      }
      
      public static function get PETSTUDYWINDOW_STRONG_TAB() : String
      {
         return LangUtil.get("PETSTUDYWINDOW_STRONG_TAB");
      }
      
      public static function get PETLAYERTAB_JIN_JIE_PROMPT_1() : String
      {
         return LangUtil.get("PETLAYERTAB_JIN_JIE_PROMPT_1");
      }
      
      public static function get PETLAYERTAB_JIN_JIE_PROMPT_2() : String
      {
         return LangUtil.get("PETLAYERTAB_JIN_JIE_PROMPT_2");
      }
      
      public static function get PETLAYERTAB_JIN_JIE_PROMPT_3() : Array
      {
         return [PETLAYERTAB_JIN_JIE_PROMPT_3_1,PETLAYERTAB_JIN_JIE_PROMPT_3_2,PETLAYERTAB_JIN_JIE_PROMPT_3_3,PETLAYERTAB_JIN_JIE_PROMPT_3_4,PETLAYERTAB_JIN_JIE_PROMPT_3_5,PETLAYERTAB_JIN_JIE_PROMPT_3_6];
      }
      
      public static function get PROM_MAXMP_GET() : String
      {
         return LangUtil.get("PROM_MAXMP_GET");
      }
      
      public static function get ACTIVITY_TAB_BTNS_1() : String
      {
         return LangUtil.get("ACTIVITY_TAB_BTNS_1");
      }
      
      public static function get ACTIVITY_TAB_BTNS_2() : String
      {
         return LangUtil.get("ACTIVITY_TAB_BTNS_2");
      }
      
      public static function get ACTIVITY_TAB_BTNS_3() : String
      {
         return LangUtil.get("ACTIVITY_TAB_BTNS_3");
      }
      
      public static function get ACTIVITY_TAB_BTNS_4() : String
      {
         return LangUtil.get("ACTIVITY_TAB_BTNS_4");
      }
      
      public static function get FRIEND_DEL() : String
      {
         return LangUtil.get("FRIEND_DEL");
      }
      
      public static function get FAMILLY_FLAG_COUNT_INPUT() : String
      {
         return LangUtil.get("FAMILLY_FLAG_COUNT_INPUT");
      }
      
      public static function get NO_ENOUGH_MONEY() : String
      {
         return LangUtil.get("NO_ENOUGH_MONEY");
      }
      
      public static function get KEYBOARD_SHORTCUT_KEY_SKILL() : String
      {
         return LangUtil.get("KEYBOARD_SHORTCUT_KEY_SKILL");
      }
      
      public static function get BUYEQP_WINDOW_TITLE() : String
      {
         return LangUtil.get("BUYEQP_WINDOW_TITLE");
      }
      
      public static function get PUBLIC_CHAT_CD() : String
      {
         return LangUtil.get("PUBLIC_CHAT_CD");
      }
      
      public static function get KEYBOARD_SHORTCUT_KEY_CHAR() : String
      {
         return LangUtil.get("KEYBOARD_SHORTCUT_KEY_CHAR");
      }
      
      public static function get COPY_FINISH_WINDOW_LUCKYBIRD_TIME() : String
      {
         return LangUtil.get("COPY_FINISH_WINDOW_LUCKYBIRD_TIME");
      }
      
      public static function get YU_LIAN_JIN_JIE_DESCS_1() : String
      {
         return LangUtil.get("YU_LIAN_JIN_JIE_DESCS_1");
      }
      
      public static function get YU_LIAN_JIN_JIE_DESCS_2() : String
      {
         return LangUtil.get("YU_LIAN_JIN_JIE_DESCS_2");
      }
      
      public static function get YU_LIAN_JIN_JIE_DESCS_3() : String
      {
         return LangUtil.get("YU_LIAN_JIN_JIE_DESCS_3");
      }
      
      public static function get MENU_SHENGJIE() : String
      {
         return LangUtil.get("MENU_SHENGJIE");
      }
      
      public static function get FRIEND_ADD_BLACKLIST() : String
      {
         return LangUtil.get("FRIEND_ADD_BLACKLIST");
      }
      
      public static function get REMITCOPY_TROOP_LIST() : String
      {
         return LangUtil.get("REMITCOPY_TROOP_LIST");
      }
      
      public static function get QUEST_TRACKER_ITME_RENDERER_ZHUXIAN() : String
      {
         return LangUtil.get("QUEST_TRACKER_ITME_RENDERER_ZHUXIAN");
      }
      
      public static function get SMALL_MAP_STONE_BTN_TIP() : String
      {
         return LangUtil.get("SMALL_MAP_STONE_BTN_TIP");
      }
      
      public static function get KEYBOARD_SHORTCUT_KEY_KEYBOARD() : String
      {
         return LangUtil.get("KEYBOARD_SHORTCUT_KEY_KEYBOARD");
      }
      
      public static function get UPDATE_ITMEWINDOW() : String
      {
         return LangUtil.get("UPDATE_ITMEWINDOW");
      }
      
      public static function get FAMILLY_GONGXIAN_WINDOW_GONGXIAN() : String
      {
         return LangUtil.get("FAMILLY_GONGXIAN_WINDOW_GONGXIAN");
      }
      
      public static function get KEYBOARD_SHORTCUT_KEY_CONFRATERNITY() : String
      {
         return LangUtil.get("KEYBOARD_SHORTCUT_KEY_CONFRATERNITY");
      }
      
      public static function get CUE_GRID_TYPE_NAMES_JIAZU() : String
      {
         return LangUtil.get("CUE_GRID_TYPE_NAMES_JIAZU");
      }
      
      public static function get FRIEND_UNDEFINED_GROUP() : String
      {
         return LangUtil.get("FRIEND_UNDEFINED_GROUP");
      }
      
      public static function get FRIEND_CHOUHEN_QINGLING() : String
      {
         return LangUtil.get("FRIEND_CHOUHEN_QINGLING");
      }
      
      public static function get REMITMAP_WINDOW_TUPU() : String
      {
         return LangUtil.get("REMITMAP_WINDOW_TUPU");
      }
      
      public static function get COMMON_PLANT() : String
      {
         return LangUtil.get("COMMON_PLANT");
      }
      
      public static function get CHEMMI_VIEW() : String
      {
         return LangUtil.get("CHEMMI_VIEW");
      }
      
      public static function get GUWAN_SHOUJI_REFER_KAPIAN() : String
      {
         return LangUtil.get("GUWAN_SHOUJI_REFER_KAPIAN");
      }
      
      public static function get CHAR_AUTO_REPLY_TIP() : String
      {
         return LangUtil.get("CHAR_AUTO_REPLY_TIP");
      }
      
      public static function get TAKE_MONEY() : String
      {
         return LangUtil.get("TAKE_MONEY");
      }
      
      public static function get BIGUAN_WINDOW_CUR_TIMER() : String
      {
         return LangUtil.get("BIGUAN_WINDOW_CUR_TIMER");
      }
      
      public static function get SMALL_MAP_EQUIP_STRENGTH_BTN_TIP() : String
      {
         return LangUtil.get("SMALL_MAP_EQUIP_STRENGTH_BTN_TIP");
      }
      
      public static function get PLAYER_SHOP_WHEN() : String
      {
         return LangUtil.get("PLAYER_SHOP_WHEN");
      }
      
      public static function get REMITCOPY_LEVEL() : String
      {
         return LangUtil.get("REMITCOPY_LEVEL");
      }
      
      public static function get EQUIP_UPGRADE_CAILIAO_DESCS() : Array
      {
         return [EQUIP_UPGRADE_CAILIAO_DESCS_1,EQUIP_UPGRADE_CAILIAO_DESCS_2];
      }
      
      public static function get SHOULIJIAN_PANEL_JIE() : String
      {
         return LangUtil.get("SHOULIJIAN_PANEL_JIE");
      }
      
      public static function get FAMILLY_MANAGER_CHAKAN_JIAZU() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_CHAKAN_JIAZU");
      }
      
      public static function get FAMILLY_FLAG_WINDOW_BU_XIUFU_FLAG() : String
      {
         return LangUtil.get("FAMILLY_FLAG_WINDOW_BU_XIUFU_FLAG");
      }
      
      public static function get PROM_CRIMBE_GET() : String
      {
         return LangUtil.get("PROM_CRIMBE_GET");
      }
      
      public static function get COIN_BALANCE() : String
      {
         return LangUtil.get("COIN_BALANCE");
      }
      
      public static function get CHARACTOR_GOLD_COIN() : String
      {
         return LangUtil.get("CHARACTOR_GOLD_COIN");
      }
      
      public static function get SKILL_ATTACK_RANGES_1() : String
      {
         return LangUtil.get("SKILL_ATTACK_RANGES_1");
      }
      
      public static function get SKILL_ATTACK_RANGES_2() : String
      {
         return LangUtil.get("SKILL_ATTACK_RANGES_2");
      }
      
      public static function get SKILL_ATTACK_RANGES_3() : String
      {
         return LangUtil.get("SKILL_ATTACK_RANGES_3");
      }
      
      public static function get SKILL_ATTACK_RANGES_4() : String
      {
         return LangUtil.get("SKILL_ATTACK_RANGES_4");
      }
      
      public static function get SORRY_LEFTTIME() : String
      {
         return LangUtil.get("SORRY_LEFTTIME");
      }
      
      public static function get FAMILLY_LIST_WINDOW_RENSHU() : String
      {
         return LangUtil.get("FAMILLY_LIST_WINDOW_RENSHU");
      }
      
      public static function get WORLD_MAP_QIANWANG() : String
      {
         return LangUtil.get("WORLD_MAP_QIANWANG");
      }
      
      public static function get SYSTEM_CONFIG_FORBID_TROOP_INVITE() : String
      {
         return LangUtil.get("SYSTEM_CONFIG_FORBID_TROOP_INVITE");
      }
      
      public static function get TROOP_NEAR_NO_TROOP() : String
      {
         return LangUtil.get("TROOP_NEAR_NO_TROOP");
      }
      
      public static function get CHAR_SECOND_ATTR_STRONG_TIP() : String
      {
         return LangUtil.get("CHAR_SECOND_ATTR_STRONG_TIP");
      }
      
      public static function get FAMILLY_CREATE_EMBLEM_LENGTH_TIP() : String
      {
         return LangUtil.get("FAMILLY_CREATE_EMBLEM_LENGTH_TIP");
      }
      
      public static function get SEND_QIUHUN() : String
      {
         return LangUtil.get("SEND_QIUHUN");
      }
      
      public static function get FAMILLY__WINDOW_JIAHUI_LEVEL() : String
      {
         return LangUtil.get("FAMILLY__WINDOW_JIAHUI_LEVEL");
      }
      
      public static function get SKILL_TOOLTIP_USE_MP() : String
      {
         return LangUtil.get("SKILL_TOOLTIP_USE_MP");
      }
      
      public static function get SKILL_ATTACK_RANGES() : Array
      {
         return [SKILL_ATTACK_RANGES_1,SKILL_ATTACK_RANGES_2,SKILL_ATTACK_RANGES_3,SKILL_ATTACK_RANGES_4];
      }
      
      public static function get REMITCOPYCELL_SET_PAUSE_ON() : String
      {
         return LangUtil.get("REMITCOPYCELL_SET_PAUSE_ON");
      }
      
      public static function get JINGMAI_PANE1_ZHENQI_ALL() : String
      {
         return LangUtil.get("JINGMAI_PANE1_ZHENQI_ALL");
      }
      
      public static function get PETWINDOW_NAME() : String
      {
         return LangUtil.get("PETWINDOW_NAME");
      }
      
      public static function get PETLAYERTAB_JIN_JIE_PROMPT_3_1() : String
      {
         return LangUtil.get("PETLAYERTAB_JIN_JIE_PROMPT_3_1");
      }
      
      public static function get PETLAYERTAB_JIN_JIE_PROMPT_3_2() : String
      {
         return LangUtil.get("PETLAYERTAB_JIN_JIE_PROMPT_3_2");
      }
      
      public static function get PETLAYERTAB_JIN_JIE_PROMPT_3_3() : String
      {
         return LangUtil.get("PETLAYERTAB_JIN_JIE_PROMPT_3_3");
      }
      
      public static function get COPY_TONGGUAN_JIANGLI() : String
      {
         return LangUtil.get("COPY_TONGGUAN_JIANGLI");
      }
      
      public static function get PETLAYERTAB_JIN_JIE_PROMPT_3_5() : String
      {
         return LangUtil.get("PETLAYERTAB_JIN_JIE_PROMPT_3_5");
      }
      
      public static function get PETLAYERTAB_JIN_JIE_PROMPT_3_6() : String
      {
         return LangUtil.get("PETLAYERTAB_JIN_JIE_PROMPT_3_6");
      }
      
      public static function get JINGMAI_SOURCE_SI_MEN() : String
      {
         return LangUtil.get("JINGMAI_SOURCE_SI_MEN");
      }
      
      public static function get PETLAYERTAB_JIN_JIE_PROMPT_3_4() : String
      {
         return LangUtil.get("PETLAYERTAB_JIN_JIE_PROMPT_3_4");
      }
      
      public static function get EQUIPMENT_MATK() : String
      {
         return LangUtil.get("EQUIPMENT_MATK");
      }
      
      public static function get CHANNEL_ZHANCHANGZHONG() : String
      {
         return LangUtil.get("CHANNEL_ZHANCHANGZHONG");
      }
      
      public static function get MENDETC_WINDOW_SAY_TESHU() : String
      {
         return LangUtil.get("MENDETC_WINDOW_SAY_TESHU");
      }
      
      public static function get ACTIVITY_NOT_START_TEXT() : String
      {
         return LangUtil.get("ACTIVITY_NOT_START_TEXT");
      }
      
      public static function get RICHDEGREE_QUSET() : String
      {
         return LangUtil.get("RICHDEGREE_QUSET");
      }
      
      public static function trimLeft(param1:String) : String
      {
         var _loc2_:int = 0;
         var _loc3_:String = "";
         var _loc4_:int = 0;
         while(_loc4_ < param1.length)
         {
            _loc3_ = param1.charAt(_loc4_);
            if(_loc3_ != " ")
            {
               _loc2_ = _loc4_;
               break;
            }
            _loc4_++;
         }
         return param1.substr(_loc2_);
      }
      
      public static function get REMITCOPY_ACCEDE() : String
      {
         return LangUtil.get("REMITCOPY_ACCEDE");
      }
      
      public static function get ACTIVITY_TIP() : String
      {
         return LangUtil.get("ACTIVITY_TIP");
      }
      
      public static function get SHOP_CONFIRM_PRICE_SELL_TIP() : String
      {
         return LangUtil.get("SHOP_CONFIRM_PRICE_SELL_TIP");
      }
      
      public static function get PETSTRONGTAB_TI_SHENG_XIAO_GUO() : String
      {
         return LangUtil.get("PETSTRONGTAB_TI_SHENG_XIAO_GUO");
      }
      
      public static function get TRADE_PROSIT_SUCCEED() : String
      {
         return LangUtil.get("TRADE_PROSIT_SUCCEED");
      }
      
      public static function get MTOOTIP_STRENGH_LEVEL() : String
      {
         return LangUtil.get("MTOOTIP_STRENGH_LEVEL");
      }
      
      public static function get FAMILLY_MEMBERS_NAME() : String
      {
         return LangUtil.get("FAMILLY_MEMBERS_NAME");
      }
      
      public static function get STORAGE_GET_COIN() : String
      {
         return LangUtil.get("STORAGE_GET_COIN");
      }
      
      public static function get SKILL_PRACTISE_PERCENT() : String
      {
         return LangUtil.get("SKILL_PRACTISE_PERCENT");
      }
      
      public static function get CHARACTOR_LEVEL() : String
      {
         return LangUtil.get("CHARACTOR_LEVEL");
      }
      
      public static function get PRIZE_GET_BAND_CONTENT() : String
      {
         return LangUtil.get("PRIZE_GET_BAND_CONTENT");
      }
      
      public static function get BIGUAN_QINGZHUYI() : String
      {
         return LangUtil.get("BIGUAN_QINGZHUYI");
      }
      
      public static function get COPY_SHIYONG_WANMIJUAN_JINRU() : String
      {
         return LangUtil.get("COPY_SHIYONG_WANMIJUAN_JINRU");
      }
      
      public static function get FRIEND_TEAM() : String
      {
         return LangUtil.get("FRIEND_TEAM");
      }
      
      public static function get PUBLIC_CHAT() : String
      {
         return LangUtil.get("PUBLIC_CHAT");
      }
      
      public static function get EQUIP_STONE_WINDOW_TITLE() : String
      {
         return LangUtil.get("EQUIP_STONE_WINDOW_TITLE");
      }
      
      public static function get PETWINDOW_EXP() : String
      {
         return LangUtil.get("PETWINDOW_EXP");
      }
      
      public static function get FAMILLY_FLAGHELP_WINDOW_ENTER() : String
      {
         return LangUtil.get("FAMILLY_FLAGHELP_WINDOW_ENTER");
      }
      
      public static function get CHAR_GAIN_GOLD() : String
      {
         return LangUtil.get("CHAR_GAIN_GOLD");
      }
      
      public static function get TROOP_TAB_BTN_MY_TROOP() : String
      {
         return LangUtil.get("TROOP_TAB_BTN_MY_TROOP");
      }
      
      public static function get MTOOTIP_STONE_PRORERTIES() : String
      {
         return LangUtil.get("MTOOTIP_STONE_PRORERTIES");
      }
      
      public static function get JINGMAI_SOURCE_HUN_XIU_MEN() : String
      {
         return LangUtil.get("JINGMAI_SOURCE_HUN_XIU_MEN");
      }
      
      public static function get FAMILLY_MANAGER_SHIFO_TONGGUO() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_SHIFO_TONGGUO");
      }
      
      public static function get SYSTEM_CONFIG_FORBID_TRADE_INVITE_TIP() : String
      {
         return LangUtil.get("SYSTEM_CONFIG_FORBID_TRADE_INVITE_TIP");
      }
      
      public static function get GUAJI_COLLECT_LABEL() : String
      {
         return LangUtil.get("GUAJI_COLLECT_LABEL");
      }
      
      public static function get PERSONAL_SHOP_PERCENTAGE() : String
      {
         return LangUtil.get("PERSONAL_SHOP_PERCENTAGE");
      }
      
      public static function get STALL_UP_SHELF_BUTTON_NAME() : String
      {
         return LangUtil.get("STALL_UP_SHELF_BUTTON_NAME");
      }
      
      public static function get XIU_FU_LOAGING_NAME() : String
      {
         return LangUtil.get("XIU_FU_LOAGING_NAME");
      }
      
      public static function get STALL_WINDOW_TITLE() : String
      {
         return LangUtil.get("STALL_WINDOW_TITLE");
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_11() : Array
      {
         return [EQUIP_STRENGTH_FAIL_PROMPT_11_1,EQUIP_STRENGTH_FAIL_PROMPT_11_2,EQUIP_STRENGTH_FAIL_PROMPT_11_3];
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_12() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_12");
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_13() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_13");
      }
      
      public static function get SKILL_TOOLTIP_PASSIVIZE() : String
      {
         return LangUtil.get("SKILL_TOOLTIP_PASSIVIZE");
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_15() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_15");
      }
      
      public static function get SKILL_EFFECT_INSTRUCTION() : String
      {
         return LangUtil.get("SKILL_EFFECT_INSTRUCTION");
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_10() : Array
      {
         return [EQUIP_STRENGTH_FAIL_PROMPT_10_1,EQUIP_STRENGTH_FAIL_PROMPT_10_2,EQUIP_STRENGTH_FAIL_PROMPT_10_3];
      }
      
      public static function get FRIEND_TAB_BACKLIST() : String
      {
         return LangUtil.get("FRIEND_TAB_BACKLIST");
      }
      
      public static function get MTOOTIP_REPLEVEL() : String
      {
         return LangUtil.get("MTOOTIP_REPLEVEL");
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_14() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_14");
      }
      
      public static function get SHOULIJIAN_PANEL_GE() : String
      {
         return LangUtil.get("SHOULIJIAN_PANEL_GE");
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_16() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_16");
      }
      
      public static function get CHARACTOR_BREATH_TIP2() : String
      {
         return LangUtil.get("CHARACTOR_BREATH_TIP2");
      }
      
      public static function get QUEST_ITEM_HAND_TIP() : String
      {
         return LangUtil.get("QUEST_ITEM_HAND_TIP");
      }
      
      public static function get GREATER_USERNAME() : String
      {
         return LangUtil.get("GREATER_USERNAME");
      }
      
      public static function get QUEST_TRACKER_ITME_RENDERER_JIE_RENWU() : String
      {
         return LangUtil.get("QUEST_TRACKER_ITME_RENDERER_JIE_RENWU");
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_17() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_17");
      }
      
      public static function get LEVEL_LIMITED() : String
      {
         return LangUtil.get("LEVEL_LIMITED");
      }
      
      public static function get SMALL_MAP_BOSS_BTN_TIP() : String
      {
         return LangUtil.get("SMALL_MAP_BOSS_BTN_TIP");
      }
      
      public static function get BUYEQP_WINDOW_TOP_UP() : String
      {
         return LangUtil.get("BUYEQP_WINDOW_TOP_UP");
      }
      
      public static function get FAMILLY_MANAGER_JIESAN_JIAZU_SUCCESS() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_JIESAN_JIAZU_SUCCESS");
      }
      
      public static function get DEFFOR_DESINATION_EFFOR_LIJIN() : String
      {
         return LangUtil.get("DEFFOR_DESINATION_EFFOR_LIJIN");
      }
      
      public static function get FRIEND_CONG_BLACKLIST_YICHU() : String
      {
         return LangUtil.get("FRIEND_CONG_BLACKLIST_YICHU");
      }
      
      public static function get TROOP_NEAR_NO_CHARS() : String
      {
         return LangUtil.get("TROOP_NEAR_NO_CHARS");
      }
      
      public static function get DATA() : Array
      {
         return [{
            "title":DATA_TITLE_1,
            "content":DATA_CONTENT_1,
            "btnText":DATA_BTNTEXT_1
         },{
            "title":DATA_TITLE_2,
            "content":DATA_CONTENT_2,
            "btnText":DATA_BTNTEXT_2
         },{
            "title":DATA_TITLE_3,
            "content":DATA_CONTENT_3,
            "btnText":DATA_BTNTEXT_3
         },{
            "title":DATA_TITLE_4,
            "content":DATA_CONTENT_4,
            "btnText":DATA_BTNTEXT_4
         },{
            "title":DATA_TITLE_5,
            "content":DATA_CONTENT_5,
            "btnText":DATA_BTNTEXT_5
         },{
            "title":DATA_TITLE_6,
            "content":DATA_CONTENT_6,
            "btnText":DATA_BTNTEXT_6
         },{
            "title":DATA_TITLE_7,
            "content":DATA_CONTENT_7,
            "btnText":DATA_BTNTEXT_7
         },{
            "title":DATA_TITLE_8,
            "content":DATA_CONTENT_8,
            "btnText":DATA_BTNTEXT_8
         },{
            "title":DATA_TITLE_9,
            "content":DATA_CONTENT_9,
            "btnText":DATA_BTNTEXT_9
         },{
            "title":DATA_TITLE_10,
            "content":DATA_CONTENT_10,
            "btnText":DATA_BTNTEXT_10
         },{
            "title":DATA_TITLE_11,
            "content":DATA_CONTENT_11,
            "btnText":DATA_BTNTEXT_11
         },{
            "title":DATA_TITLE_12,
            "content":DATA_CONTENT_12,
            "btnText":DATA_BTNTEXT_12
         },{
            "title":DATA_TITLE_13,
            "content":DATA_CONTENT_13,
            "btnText":DATA_BTNTEXT_13
         },{
            "title":"",
            "content":DATA_CONTENT_14,
            "btnText":DATA_BTNTEXT_14
         },{
            "title":DATA_TITLE_15,
            "btnText":DATA_BTNTEXT_15
         },{
            "title":"",
            "btnText":""
         },{
            "title":DATA_TITLE_16,
            "content":DATA_CONTENT_16,
            "btnText":DATA_BTNTEXT_16
         },{
            "title":DATA_TITLE_17,
            "content":DATA_CONTENT_17,
            "btnText":DATA_BTNTEXT_16
         }];
      }
      
      public static function get SINGLE_MODEX_USE_TIMER() : String
      {
         return LangUtil.get("SINGLE_MODEX_USE_TIMER");
      }
      
      public static function get KEYBOARD_SHORTCUT_KEY_JUMP() : String
      {
         return LangUtil.get("KEYBOARD_SHORTCUT_KEY_JUMP");
      }
      
      public static function get REMITCOPY_DECLINE() : String
      {
         return LangUtil.get("REMITCOPY_DECLINE");
      }
      
      public static function get FAMILLY_MANAGER_ADD_SUCCEED_JIAZU() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_ADD_SUCCEED_JIAZU");
      }
      
      public static function get MENU_XILIAN() : String
      {
         return LangUtil.get("XILIAN_WINDOW_TITLE");
      }
      
      public static function get PERSONAL_SHOP_SELL() : String
      {
         return LangUtil.get("PERSONAL_SHOP_SELL");
      }
      
      public static function get QUEST_UNACCEPT() : String
      {
         return LangUtil.get("QUEST_UNACCEPT");
      }
      
      public static function get SHOULIJIAN_PANEL_TESHU_NEGNLI() : String
      {
         return LangUtil.get("SHOULIJIAN_PANEL_TESHU_NEGNLI");
      }
      
      public static function get STALL_RECORD_LABEL() : String
      {
         return LangUtil.get("STALL_RECORD_LABEL");
      }
      
      public static function get PRIZE_GETED() : String
      {
         return LangUtil.get("PRIZE_GETED");
      }
      
      public static function get ENLARGE_PACK_COUNT_2() : String
      {
         return LangUtil.get("ENLARGE_PACK_COUNT_2");
      }
      
      public static function get MEET_NPC_QUEST() : String
      {
         return LangUtil.get("MEET_NPC_QUEST");
      }
      
      public static function get PRIZE_CODE_WINDOW_LIPIN() : String
      {
         return LangUtil.get("PRIZE_CODE_WINDOW_LIPIN");
      }
      
      public static function get ENLARGE_PACK_COUNT_1() : String
      {
         return LangUtil.get("ENLARGE_PACK_COUNT_1");
      }
      
      public static function get WASH_POINT() : String
      {
         return LangUtil.get("WASH_POINT");
      }
      
      public static function get BIGUAN_DANBEI() : String
      {
         return LangUtil.get("BIGUAN_DANBEI");
      }
      
      public static function get GUAJI_DRUG_COMBOX_STRS() : Array
      {
         return [GUAJI_DRUG_COMBOX_STRS_1,GUAJI_DRUG_COMBOX_STRS_2];
      }
      
      public static function get KEYBOARD_TIP_ALL_RESET() : String
      {
         return LangUtil.get("KEYBOARD_TIP_ALL_RESET");
      }
      
      public static function get PETINFOWINDOW_TITLE() : String
      {
         return LangUtil.get("PETINFOWINDOW_TITLE");
      }
      
      public static function get UILOGINPANEL_TITLE() : String
      {
         return LangUtil.get("UILOGINPANEL_TITLE");
      }
      
      public static function get QUEST_FINISHED_QUEST() : String
      {
         return LangUtil.get("QUEST_FINISHED_QUEST");
      }
      
      public static function get MULTIFUNCTIONAL() : String
      {
         return LangUtil.get("MULTIFUNCTIONAL");
      }
      
      public static function get FAMILLY_LIST_WINDOW_ZIDONG_ZHAOREN() : String
      {
         return LangUtil.get("FAMILLY_LIST_WINDOW_ZIDONG_ZHAOREN");
      }
      
      public static function get KEYBOARD_TITLE() : String
      {
         return LangUtil.get("KEYBOARD_TITLE");
      }
      
      public static function get FRIENDCHAT_WINDOW_TITLE() : String
      {
         return LangUtil.get("FRIENDCHAT_WINDOW_TITLE");
      }
      
      public static function get SHOULIJIAN_PANEL_SAY() : String
      {
         return LangUtil.get("SHOULIJIAN_PANEL_SAY");
      }
      
      public static function get ZUDUI_MODE() : String
      {
         return LangUtil.get("ZUDUI_MODE");
      }
      
      public static function get BIGUAN_WINDOW_TITLE() : String
      {
         return LangUtil.get("BIGUAN_WINDOW_TITLE");
      }
      
      public static function get COPY_WU() : String
      {
         return LangUtil.get("COPY_WU");
      }
      
      public static function get SAVE_AND_TAKE_BATCH() : String
      {
         return LangUtil.get("SAVE_AND_TAKE_BATCH");
      }
      
      public static function get EQUIPMENT_INCPAD() : String
      {
         return LangUtil.get("EQUIPMENT_INCPAD");
      }
      
      public static function get BACK_RELIVE_TITLE() : String
      {
         return LangUtil.get("BACK_RELIVE_TITLE");
      }
      
      public static function get JINGMAI_SOURCE_XIU_MEN() : String
      {
         return LangUtil.get("JINGMAI_SOURCE_XIU_MEN");
      }
      
      public static function get LINE() : String
      {
         return LangUtil.get("LINE");
      }
      
      public static function get LABEL_STRINGS() : Array
      {
         return [LABEL_STRINGS_1,LABEL_STRINGS_2,LABEL_STRINGS_3,LABEL_STRINGS_4,LABEL_STRINGS_5,LABEL_STRINGS_6];
      }
      
      public static function get MTOOTIP_SALE_TOTAL_PRICE() : String
      {
         return LangUtil.get("MTOOTIP_SALE_TOTAL_PRICE");
      }
      
      public static function get MENDETC_WINDOW_SAY_POTONG() : String
      {
         return LangUtil.get("MENDETC_WINDOW_SAY_POTONG");
      }
      
      public static function get MTOOTIP_INLAY_ARRT() : String
      {
         return LangUtil.get("MTOOTIP_INLAY_ARRT");
      }
      
      public static function get CHARACTOR_BTN_BI_SHI() : String
      {
         return LangUtil.get("CHARACTOR_BTN_BI_SHI");
      }
      
      public static function get CHAR_ADD_ALL_POINT_TIP() : String
      {
         return LangUtil.get("CHAR_ADD_ALL_POINT_TIP");
      }
      
      public static function get SHOP_SALE() : String
      {
         return LangUtil.get("SHOP_SALE");
      }
      
      public static function get PERSONAL_SHOP_500W_HEREINBEFORE_COIN() : String
      {
         return LangUtil.get("PERSONAL_SHOP_500W_HEREINBEFORE_COIN");
      }
      
      public static function get JINGJICHANG_WEIKAIFANG() : String
      {
         return LangUtil.get("JINGJICHANG_WEIKAIFANG");
      }
      
      public static function get STRENGTH_LOAGING_NAME() : String
      {
         return LangUtil.get("STRENGTH_LOAGING_NAME");
      }
      
      public static function get PETSTRONGTAB_STRONG_NAMES_1() : String
      {
         return LangUtil.get("PETSTRONGTAB_STRONG_NAMES_1");
      }
      
      public static function get PETSTRONGTAB_STRONG_NAMES_2() : String
      {
         return LangUtil.get("PETSTRONGTAB_STRONG_NAMES_2");
      }
      
      public static function get PRIZE_CURRENT_MONTH_TIME_TEXT() : String
      {
         return LangUtil.get("PRIZE_CURRENT_MONTH_TIME_TEXT");
      }
      
      public static function get PETSTRONGTAB_STRONG_NAMES_4() : String
      {
         return LangUtil.get("PETSTRONGTAB_STRONG_NAMES_4");
      }
      
      public static function get PETSTRONGTAB_STRONG_NAMES_5() : String
      {
         return LangUtil.get("PETSTRONGTAB_STRONG_NAMES_5");
      }
      
      public static function get PETSTRONGTAB_STRONG_NAMES_6() : String
      {
         return LangUtil.get("PETSTRONGTAB_STRONG_NAMES_6");
      }
      
      public static function get PETWINDOW_FANGCHENG_OPERATION_PROMPT_1() : String
      {
         return LangUtil.get("PETWINDOW_FANGCHENG_OPERATION_PROMPT_1");
      }
      
      public static function get HUO_YUE_INTRO() : String
      {
         return LangUtil.get("ACTIVITY_INTRO");
      }
      
      public static function get PETSTRONGTAB_STRONG_NAMES_3() : String
      {
         return LangUtil.get("PETSTRONGTAB_STRONG_NAMES_3");
      }
      
      public static function get SKILL_TAB_BTN_TEXTS_1() : String
      {
         return LangUtil.get("SKILL_TAB_BTN_TEXTS_1");
      }
      
      public static function get SKILL_TAB_BTN_TEXTS_2() : String
      {
         return LangUtil.get("SKILL_TAB_BTN_TEXTS_2");
      }
      
      public static function get SKILL_TAB_BTN_TEXTS_3() : String
      {
         return LangUtil.get("SKILL_TAB_BTN_TEXTS_3");
      }
      
      public static function get CHARACTOR_RECOMMEND_BTN() : String
      {
         return LangUtil.get("CHARACTOR_RECOMMEND_BTN");
      }
      
      public static function get PETLAYERTAB_JIN_JIE_CAO_ZUO_PRPMPT() : String
      {
         return LangUtil.get("PETLAYERTAB_JIN_JIE_CAO_ZUO_PRPMPT");
      }
      
      public static function get KEYBOARD_SHORTCUT_KEY_DOWN() : String
      {
         return LangUtil.get("KEYBOARD_SHORTCUT_KEY_DOWN");
      }
      
      public static function get PERSONAL_SHOP_SELL_UNIT() : String
      {
         return LangUtil.get("PERSONAL_SHOP_SELL_UNIT");
      }
      
      public static function get CHARACTOR_EXP_TIP2() : String
      {
         return LangUtil.get("CHARACTOR_EXP_TIP2");
      }
      
      public static function get SHOUYI_ZHENQI() : String
      {
         return LangUtil.get("SHOUYI_ZHENQI");
      }
      
      public static function replaceString(param1:String, ... rest) : String
      {
         var _loc4_:String = null;
         var _loc5_:RegExp = null;
         var _loc3_:int = 1;
         for each(_loc4_ in rest)
         {
            _loc5_ = new RegExp("%" + _loc3_,"g");
            param1 = param1.replace(_loc5_,_loc4_);
            _loc3_++;
         }
         return param1;
      }
      
      public static function get CHAPTER() : String
      {
         return LangUtil.get("CHAPTER");
      }
      
      public static function get SKILL_TAB_BTN_TEXTS_4() : String
      {
         return LangUtil.get("SKILL_TAB_BTN_TEXTS_4");
      }
      
      public static function get SKILL_TAB_BTN_TEXTS_5() : String
      {
         return LangUtil.get("SKILL_TAB_BTN_TEXTS_5");
      }
      
      public static function get PETWINDOW_FANGCHENG_OPERATION_PROMPT_2() : String
      {
         return LangUtil.get("PETWINDOW_FANGCHENG_OPERATION_PROMPT_2");
      }
      
      public static function get EQUIPMENT_TAMING() : String
      {
         return LangUtil.get("EQUIPMENT_TAMING");
      }
      
      public static function get EQUIP_STONE_TAB_NAMES() : Array
      {
         return [EQUIP_STONE_TAB_NAMES_1,EQUIP_STONE_TAB_NAMES_2,EQUIP_STONE_TAB_NAMES_3];
      }
      
      public static function get COPY_JINRU() : String
      {
         return LangUtil.get("COPY_JINRU");
      }
      
      public static function get QUEST_DIALOG_GUAJI() : String
      {
         return LangUtil.get("QUEST_DIALOG_GUAJI");
      }
      
      public static function get CHARACTOR_HEREINBEFORE_LEVEL() : String
      {
         return LangUtil.get("CHARACTOR_HEREINBEFORE_LEVEL");
      }
      
      public static function get DEFFOR_DESINATION_CURRENT() : String
      {
         return LangUtil.get("DEFFOR_DESINATION_CURRENT");
      }
      
      public static function get COMMON_JIN_JIE_SUCCESS_PRPMPT() : String
      {
         return LangUtil.get("COMMON_JIN_JIE_SUCCESS_PRPMPT");
      }
      
      public static function get ITEM_ANY_JOB_OK() : String
      {
         return LangUtil.get("ITEM_ANY_JOB_OK");
      }
      
      public static function get FAMILLY_MANAGER_RENMING_JINGYING() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_RENMING_JINGYING");
      }
      
      public static function get MENU_CHONGWUPEIDAI() : String
      {
         return LangUtil.get("MENU_CHONGWUPEIDAI");
      }
      
      public static function get SUCCESS_WINDOW_PACK_FULL() : String
      {
         return LangUtil.get("SUCCESS_WINDOW_PACK_FULL");
      }
      
      public static function get EQUIPMENT_INCPDD() : String
      {
         return LangUtil.get("EQUIPMENT_INCPDD");
      }
      
      public static function get TRADE_WINDOW_TITLE() : String
      {
         return LangUtil.get("TRADE_WINDOW_TITLE");
      }
      
      public static function get KEYBOARD_SHORTCUT_KEY_TAKE_PET() : String
      {
         return LangUtil.get("KEYBOARD_SHORTCUT_KEY_TAKE_PET");
      }
      
      public static function get EQUIP_UPGRADE_CHECK_LABEL() : String
      {
         return LangUtil.get("EQUIP_UPGRADE_CHECK_LABEL");
      }
      
      public static function get UNION_QUITE_CHAT_TIP_SENDED_INVITE() : String
      {
         return LangUtil.get("UNION_QUITE_CHAT_TIP_SENDED_INVITE");
      }
      
      public static function get REBORN_TIAN_SHENG_PROP() : String
      {
         return LangUtil.get("REBORN_TIAN_SHENG_PROP");
      }
      
      public static function get DETAILS_TIMES_MAXHP() : String
      {
         return LangUtil.get("DETAILS_TIMES_MAXHP");
      }
      
      public static function get BUYEQP_WINDOW_LACK_BALANCE() : String
      {
         return LangUtil.get("BUYEQP_WINDOW_LACK_BALANCE");
      }
      
      public static function get FAMILLY_FLAG_WINDOW_MODIFY_FLAG() : String
      {
         return LangUtil.get("FAMILLY_FLAG_WINDOW_MODIFY_FLAG");
      }
      
      public static function get PROM_MP_GET() : String
      {
         return LangUtil.get("PROM_MP_GET");
      }
      
      public static function get GAME_PLAYER_NAME() : String
      {
         return LangUtil.get("GAME_PLAYER_NAME");
      }
      
      public static function get CHANGE_FLOW() : String
      {
         return LangUtil.get("CHANGE_FLOW");
      }
      
      public static function get SKILL_FLOOR() : String
      {
         return LangUtil.get("SKILL_FLOOR");
      }
      
      public static function get CHARACTOR_BREATH() : String
      {
         return LangUtil.get("CHARACTOR_BREATH");
      }
      
      public static function get FAMILLY_MANAGER_BUNENG_KAICHU_ZIJI() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_BUNENG_KAICHU_ZIJI");
      }
      
      public static function get FAMILLY_WINDOW_CHENGYUAN_INFO() : String
      {
         return LangUtil.get("FAMILLY_WINDOW_CHENGYUAN_INFO");
      }
      
      public static function get FAMILLY__WINDOW_JIACHENG_SHUXING() : String
      {
         return LangUtil.get("FAMILLY__WINDOW_JIACHENG_SHUXING");
      }
      
      public static function get FRIEND_CHAT() : String
      {
         return LangUtil.get("FRIEND_CHAT");
      }
      
      public static function get SINGLE_MODEX_SAY() : String
      {
         return LangUtil.get("SINGLE_MODEX_SAY");
      }
      
      public static function get START_SHUANGXIU() : String
      {
         return LangUtil.get("START_SHUANGXIU");
      }
      
      public static function get NICKNAME() : String
      {
         return LangUtil.get("NICKNAME");
      }
      
      public static function get QUEST_TRACKER_KEWAN_NEIRONG() : String
      {
         return LangUtil.get("QUEST_TRACKER_KEWAN_NEIRONG");
      }
      
      public static function get FAMILLY_WINDOW_JIAZU_LEVEL_MAX() : String
      {
         return LangUtil.get("FAMILLY_WINDOW_JIAZU_LEVEL_MAX");
      }
      
      public static function get STALL_UPSHELF_WINDOW_ITEM_NAME() : String
      {
         return LangUtil.get("STALL_UPSHELF_WINDOW_ITEM_NAME");
      }
      
      public static function get TRADE_PET_LIST() : String
      {
         return LangUtil.get("TRADE_PET_LIST");
      }
      
      public static function get ITEM_ATTR_NAME_MAXHP() : String
      {
         return LangUtil.get("ITEM_ATTR_NAME_MAXHP");
      }
      
      public static function get FAMILLY_FLAG_WINDOW_MAX_COUNT() : String
      {
         return LangUtil.get("FAMILLY_FLAG_WINDOW_MAX_COUNT");
      }
      
      public static function get PETSTRONGTAB_STRONG_PRPMPT_1() : String
      {
         return LangUtil.get("PETSTRONGTAB_STRONG_PRPMPT_1");
      }
      
      public static function get CHAR_FIRST_ATTR_ATTACK() : String
      {
         return LangUtil.get("CHAR_FIRST_ATTR_ATTACK");
      }
      
      public static function get MY_TROOP_PANE_DUIWU() : String
      {
         return LangUtil.get("MY_TROOP_PANE_DUIWU");
      }
      
      public static function get PETSTRONGTAB_STRONG_PRPMPT_4() : String
      {
         return LangUtil.get("PETSTRONGTAB_STRONG_PRPMPT_4");
      }
      
      public static function get SKILL_UPGRADE_BTN_TEXT() : String
      {
         return LangUtil.get("SKILL_UPGRADE_BTN_TEXT");
      }
      
      public static function get PETSTRONGTAB_STRONG_PRPMPT_2() : String
      {
         return LangUtil.get("PETSTRONGTAB_STRONG_PRPMPT_2");
      }
      
      public static function get PETSTRONGTAB_STRONG_PRPMPT_3() : String
      {
         return LangUtil.get("PETSTRONGTAB_STRONG_PRPMPT_3");
      }
      
      public static function get MY_FRIEND() : String
      {
         return LangUtil.get("MY_FRIEND");
      }
      
      public static function get PERSONAL_SHOP_30_PERCENTAGE() : String
      {
         return LangUtil.get("PERSONAL_SHOP_30_PERCENTAGE");
      }
      
      public static function get COLOR_MID_PROM() : String
      {
         return LangUtil.get("COLOR_MID_PROM");
      }
      
      public static function get QUEST_TRACKER_ITME_RENDERER_RIHUAN() : String
      {
         return LangUtil.get("QUEST_TRACKER_ITME_RENDERER_RIHUAN");
      }
      
      public static function get BIRD_OUT_COUNT() : String
      {
         return LangUtil.get("BIRD_OUT_COUNT");
      }
      
      public static function get PETWINDOW_CHUZHAN_BTN_NAME() : String
      {
         return LangUtil.get("PETWINDOW_CHUZHAN_BTN_NAME");
      }
      
      public static function get FRIEND_TIP_INPUT_CHAR_NAME() : String
      {
         return LangUtil.get("FRIEND_TIP_INPUT_CHAR_NAME");
      }
      
      public static function get GUWAN_SHOUJI_DIAOLUO_BOSS() : String
      {
         return LangUtil.get("GUWAN_SHOUJI_DIAOLUO_BOSS");
      }
      
      public static function get COPY_FINISH() : String
      {
         return LangUtil.get("COPY_FINISH");
      }
      
      public static function get DETAILS_TIMES_JINGYAN() : String
      {
         return LangUtil.get("DETAILS_TIMES_JINGYAN");
      }
      
      public static function get MONEY() : String
      {
         return LangUtil.get("MONEY");
      }
      
      public static function get PROM_EXT() : String
      {
         return LangUtil.get("PROM_EXT");
      }
      
      public static function get LOGIN_ACCOUNT_BLOCKED() : String
      {
         return LangUtil.get("LOGIN_ACCOUNT_BLOCKED");
      }
      
      public static function get SONGZI_LV() : String
      {
         return LangUtil.get("SONGZI_LV");
      }
      
      public static function get CUE_GRID_TYPE_NAMES_XIUFU() : String
      {
         return LangUtil.get("CUE_GRID_TYPE_NAMES_XIUFU");
      }
      
      public static function get DEFFOR_DESINATION_EFFOR_HP() : String
      {
         return LangUtil.get("DEFFOR_DESINATION_EFFOR_HP");
      }
      
      public static function get THROUGHALLMAI_WINDOW_TITLE() : String
      {
         return LangUtil.get("THROUGHALLMAI_WINDOW_TITLE");
      }
      
      public static function get PETINFOWINDOW_LABEL_EXP() : String
      {
         return LangUtil.get("PETINFOWINDOW_LABEL_EXP");
      }
      
      public static function get COPY_TIP() : String
      {
         return LangUtil.get("COPY_TIP");
      }
      
      public static function get PETFAITHTAB_YONG_YOU_KOU_LIANG() : String
      {
         return LangUtil.get("PETFAITHTAB_YONG_YOU_KOU_LIANG");
      }
      
      public static function get THROUGH_SHOULIJIAN_WINDOW_SAY() : String
      {
         return LangUtil.get("THROUGH_SHOULIJIAN_WINDOW_SAY");
      }
      
      public static function get EQUIPMENT_ENCHASE_ADD() : String
      {
         return LangUtil.get("EQUIPMENT_ENCHASE_ADD");
      }
      
      public static function get EQUIPMENT_SHOES() : String
      {
         return LangUtil.get("EQUIPMENT_SHOES");
      }
      
      public static function get PRIZE_ONLINE_PANE2_WEI_HUOJIANG() : String
      {
         return LangUtil.get("PRIZE_ONLINE_PANE2_WEI_HUOJIANG");
      }
      
      public static function get GATEINFO_GATE_NAME() : String
      {
         return LangUtil.get("GATEINFO_GATE_NAME");
      }
      
      public static function get CHAR_FIRST_ATTR_DEFENCE() : String
      {
         return LangUtil.get("CHAR_FIRST_ATTR_DEFENCE");
      }
      
      public static function get SKILL_TOOLTIP_DESC() : String
      {
         return LangUtil.get("SKILL_TOOLTIP_DESC");
      }
      
      public static function get FAMILLY_GONGXIAN_WINDOW_CHUNSHU() : String
      {
         return LangUtil.get("FAMILLY_GONGXIAN_WINDOW_CHUNSHU");
      }
      
      public static function get YU_LIAN_TAB_BUTTON_NAMES() : Array
      {
         return [YU_LIAN_TAB_BUTTON_NAMES_1,YU_LIAN_TAB_BUTTON_NAMES_2,YU_LIAN_TAB_BUTTON_NAMES_3];
      }
      
      public static function get SKILL_TOOLTIP_STUDY() : String
      {
         return LangUtil.get("SKILL_TOOLTIP_STUDY");
      }
      
      public static function get FRIEND_PRIVATE() : String
      {
         return LangUtil.get("FRIEND_PRIVATE");
      }
      
      public static function get GUAJI_AUTO_USE_ZHENQI_LABEL() : String
      {
         return LangUtil.get("GUAJI_AUTO_USE_ZHENQI_LABEL");
      }
      
      public static function get GUWAN_SHOUJI_PREMIUM() : String
      {
         return LangUtil.get("GUWAN_SHOUJI_PREMIUM");
      }
      
      public static function get GUAJI_QULITY_COMBOX_STRS() : Array
      {
         return [GUAJI_QULITY_COMBOX_STRS_1,GUAJI_QULITY_COMBOX_STRS_2,GUAJI_QULITY_COMBOX_STRS_3,GUAJI_QULITY_COMBOX_STRS_4,GUAJI_QULITY_COMBOX_STRS_5];
      }
      
      public static function get FAMILLY_FLAG_WINDOW_OTHER() : String
      {
         return LangUtil.get("FAMILLY_FLAG_WINDOW_OTHER");
      }
      
      public static function get FRIEND_TAB_CHOU_REN() : String
      {
         return LangUtil.get("FRIEND_TAB_CHOU_REN");
      }
      
      public static function get POPUT_TRADE() : String
      {
         return LangUtil.get("POPUT_TRADE");
      }
      
      public static function get FRIEND_TIP_INPUT_FRIEND_NAME() : String
      {
         return LangUtil.get("FRIEND_TIP_INPUT_FRIEND_NAME");
      }
      
      public static function get TRADE_BU_NENG_SHU_RU_XIAO_YI_DE_ZHI() : String
      {
         return LangUtil.get("TRADE_BU_NENG_SHU_RU_XIAO_YI_DE_ZHI");
      }
      
      public static function get PETWINDOW_FUSHEN_TIP() : String
      {
         return LangUtil.get("PETWINDOW_FUSHEN_TIP");
      }
      
      public static function get EQUIPMENT_SERIES_DATA_DESC_1() : String
      {
         return LangUtil.get("EQUIPMENT_SERIES_DATA_DESC_1");
      }
      
      public static function get EQUIPMENT_SERIES_DATA_DESC_2() : String
      {
         return LangUtil.get("EQUIPMENT_SERIES_DATA_DESC_2");
      }
      
      public static function get EQUIPMENT_SERIES_DATA_DESC_3() : String
      {
         return LangUtil.get("EQUIPMENT_SERIES_DATA_DESC_3");
      }
      
      public static function get EQUIPMENT_SERIES_DATA_DESC_4() : String
      {
         return LangUtil.get("EQUIPMENT_SERIES_DATA_DESC_4");
      }
      
      public static function get EQUIP_STRENGTH_DESC_TEMPLATE_7_3() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_DESC_TEMPLATE_7_3");
      }
      
      public static function get SYSTEM_CONFIG_HIDE_ZHEN_PING_TIP() : String
      {
         return LangUtil.get("SYSTEM_CONFIG_HIDE_ZHEN_PING_TIP");
      }
      
      public static function get YU_LIAN_JIN_JIE_DESCS() : Array
      {
         return [YU_LIAN_JIN_JIE_DESCS_1,YU_LIAN_JIN_JIE_DESCS_2,YU_LIAN_JIN_JIE_DESCS_3];
      }
      
      public static function get EQUIPMENT_INC_WEAPON_ACCURACY() : String
      {
         return LangUtil.get("EQUIPMENT_INC_WEAPON_ACCURACY");
      }
      
      public static function get EQUIP_STRENGTH_DESC_TEMPLATE_7_2() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_DESC_TEMPLATE_7_2");
      }
      
      public static function get EQUIP_STRENGTH_DESC_TEMPLATE_7_4() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_DESC_TEMPLATE_7_4");
      }
      
      public static function get STORAGE_CONFIRM_SAVE_TIP_SAVE_MORE_TIP() : String
      {
         return LangUtil.get("STORAGE_CONFIRM_SAVE_TIP_SAVE_MORE_TIP");
      }
      
      public static function get EQUIPMENT_INLAY_TIP() : String
      {
         return LangUtil.get("EQUIPMENT_INLAY_TIP");
      }
      
      public static function get BAILIAN_WINDOW_COUNT() : String
      {
         return LangUtil.get("BAILIAN_WINDOW_COUNT");
      }
      
      public static function get STALL_LIST_WINDOW_IS_PET_NAME() : String
      {
         return LangUtil.get("STALL_LIST_WINDOW_IS_PET_NAME");
      }
      
      public static function get JOB_FIRE_NAME() : String
      {
         return LangUtil.get("JOB_FIRE_NAME");
      }
      
      public static function get PRIZE_ACTIVITY_PANEL_COUNT_LABEL() : String
      {
         return LangUtil.get("PRIZE_ACTIVITY_PANEL_COUNT_LABEL");
      }
      
      public static function get SHOULIJIAN_PANEL_CURRENT_XIULIAN_LEVEL() : String
      {
         return LangUtil.get("SHOULIJIAN_PANEL_CURRENT_XIULIAN_LEVEL");
      }
      
      public static function get PROM_MONEY_GET() : String
      {
         return LangUtil.get("PROM_MONEY_GET");
      }
      
      public static function get PETWINDOW_CHUZHAN_OPERATION_PROMPT_1() : String
      {
         return LangUtil.get("PETWINDOW_CHUZHAN_OPERATION_PROMPT_1");
      }
      
      public static function get ACTIVITY_CHECKBOX_TEXT_COPY() : String
      {
         return LangUtil.get("ACTIVITY_CHECKBOX_TEXT_COPY");
      }
      
      public static function get REPLENISH_MENU() : String
      {
         return LangUtil.get("REPLENISH_MENU");
      }
      
      public static function get DETAILS_TIMES_MAXMP() : String
      {
         return LangUtil.get("DETAILS_TIMES_MAXMP");
      }
      
      public static function get STALL_LIST_WINDOW_KEY() : String
      {
         return LangUtil.get("STALL_LIST_WINDOW_KEY");
      }
      
      public static function get CUE_GRID_TYPE_NAMES_SHUANGXIU() : String
      {
         return LangUtil.get("CUE_GRID_TYPE_NAMES_SHUANGXIU");
      }
      
      public static function get YU_LIAN_GOU_YU_RESET_DESCS_1() : String
      {
         return LangUtil.get("YU_LIAN_GOU_YU_RESET_DESCS_1");
      }
      
      public static function get EQUIP_STONE_EXTIRPATE_DESCS() : Array
      {
         return [EQUIP_STONE_EXTIRPATE_DESCS_1,EQUIP_STONE_EXTIRPATE_DESCS_2,EQUIP_STONE_EXTIRPATE_DESCS_3];
      }
      
      public static function get YU_LIAN_GOU_YU_RESET_DESCS_3() : String
      {
         return LangUtil.get("YU_LIAN_GOU_YU_RESET_DESCS_3");
      }
      
      public static function get ACTIVITY_TITLE() : String
      {
         return LangUtil.get("ACTIVITY_TITLE");
      }
      
      public static function get SHOULIJIAN_PANEL_WEIXIULIAN() : String
      {
         return LangUtil.get("SHOULIJIAN_PANEL_WEIXIULIAN");
      }
      
      public static function get FRIEND_YIRU_BLACKLIST() : String
      {
         return LangUtil.get("FRIEND_YIRU_BLACKLIST");
      }
      
      public static function get JINGMAI_SOURCE_HP() : String
      {
         return LangUtil.get("JINGMAI_SOURCE_HP");
      }
      
      public static function get YU_LIAN_GOU_YU_RESET_DESCS_2() : String
      {
         return LangUtil.get("YU_LIAN_GOU_YU_RESET_DESCS_2");
      }
      
      public static function get GUAJI_LEVEL_COMBOX_STRS() : Array
      {
         return [{
            "label":GUAJI_LEVEL_COMBOX_STRS_LABEL_1,
            "data":-1
         },{
            "label":GUAJI_LEVEL_COMBOX_STRS_LABEL_2,
            "data":20
         },{
            "label":GUAJI_LEVEL_COMBOX_STRS_LABEL_3,
            "data":40
         },{
            "label":GUAJI_LEVEL_COMBOX_STRS_LABEL_4,
            "data":60
         },{
            "label":GUAJI_LEVEL_COMBOX_STRS_LABEL_5,
            "data":80
         },{
            "label":GUAJI_LEVEL_COMBOX_STRS_LABEL_6,
            "data":100
         },{
            "label":GUAJI_LEVEL_COMBOX_STRS_LABEL_7,
            "data":120
         }];
      }
      
      public static function get SKILL_STATE() : String
      {
         return LangUtil.get("SKILL_STATE");
      }
      
      public static function get BUYEQP_WINDOW_CONSUMABLE() : String
      {
         return LangUtil.get("BUYEQP_WINDOW_CONSUMABLE");
      }
      
      public static function get TRADK_YUANBAO() : String
      {
         return LangUtil.get("TRADK_YUANBAO");
      }
      
      public static function get ITEM_ATTR_NAME_MAXMP() : String
      {
         return LangUtil.get("ITEM_ATTR_NAME_MAXMP");
      }
      
      public static function get FUBENLING_WINDOW_TITLE() : String
      {
         return LangUtil.get("FUBENLING_WINDOW_TITLE");
      }
      
      public static function get STALL_LIST_WINDOW_TOTAL() : String
      {
         return LangUtil.get("STALL_LIST_WINDOW_TOTAL");
      }
      
      public static function get WORLD_MAP_SEARCH() : String
      {
         return LangUtil.get("WORLD_MAP_SEARCH");
      }
      
      public static function get SYSTEM_CONFIG_HIDE_OTHER_CHAR_NAME() : String
      {
         return LangUtil.get("SYSTEM_CONFIG_HIDE_OTHER_CHAR_NAME");
      }
      
      public static function get EQUIP_STONE_COMPOSITE_DESCS() : Array
      {
         return [EQUIP_STONE_COMPOSITE_DESCS_1,EQUIP_STONE_COMPOSITE_DESCS_2,EQUIP_STONE_COMPOSITE_DESCS_3];
      }
      
      public static function get FAMILLY_LIST_WINDOW_CREATE_JIAZU() : String
      {
         return LangUtil.get("FAMILLY_LIST_WINDOW_CREATE_JIAZU");
      }
      
      public static function get ITEM_ATTR_NAME_ATK() : String
      {
         return LangUtil.get("ITEM_ATTR_NAME_ATK");
      }
      
      public static function get FAMILLY_GONGXIAN_WINDOW_CURRENT_SHENGYUZHI() : String
      {
         return LangUtil.get("FAMILLY_GONGXIAN_WINDOW_CURRENT_SHENGYUZHI");
      }
      
      public static function get EQUIP_STRENGTH_DESC_TEMPLATE_7_1() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_DESC_TEMPLATE_7_1");
      }
      
      public static function get TRADE_MORE_TIP() : String
      {
         return LangUtil.get("TRADE_MORE_TIP");
      }
      
      public static function get QUEST_TRACKER_ITME_RENDERER_GUAJI() : String
      {
         return LangUtil.get("QUEST_TRACKER_ITME_RENDERER_GUAJI");
      }
      
      public static function get FAMILLY_GONGXIAN_WINDOW_QIUSHU() : String
      {
         return LangUtil.get("FAMILLY_GONGXIAN_WINDOW_QIUSHU");
      }
      
      public static function get MTOOTIP_IS_STATE_POSUI() : String
      {
         return LangUtil.get("MTOOTIP_IS_STATE_POSUI");
      }
      
      public static function get PERSONAL_SHOP_INPUT_SHOP_NAME() : String
      {
         return LangUtil.get("PERSONAL_SHOP_INPUT_SHOP_NAME");
      }
      
      public static function get DACHENG_EFFOR_WINDOW_TITLE() : String
      {
         return LangUtil.get("DACHENG_EFFOR_WINDOW_TITLE");
      }
      
      public static function get SHOP_CONFIRM_BUY_TIP() : String
      {
         return LangUtil.get("SHOP_CONFIRM_BUY_TIP");
      }
      
      public static function get GUAJI_AUTO_USE_EP_LABEL() : String
      {
         return LangUtil.get("GUAJI_AUTO_USE_EP_LABEL");
      }
      
      public static function get SELECT_CHAR_START() : String
      {
         return LangUtil.get("SELECT_CHAR_START");
      }
      
      public static function get FAMILLY_GONGXIAN_WINDOW_XUEXI_JIAZU_SKILL() : String
      {
         return LangUtil.get("FAMILLY_GONGXIAN_WINDOW_XUEXI_JIAZU_SKILL");
      }
      
      public static function get PETWINDOW_FANGSHENG_BTN_NAME() : String
      {
         return LangUtil.get("PETWINDOW_FANGSHENG_BTN_NAME");
      }
      
      public static function get COPY_MINGTIAN_JIXU() : String
      {
         return LangUtil.get("COPY_MINGTIAN_JIXU");
      }
      
      public static function get SPARE_CAPACITY() : String
      {
         return LangUtil.get("SPARE_CAPACITY");
      }
      
      public static function get FAMILLY_MANAGER_YIBEI_ZUZHANG_KAICHU() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_YIBEI_ZUZHANG_KAICHU");
      }
      
      public static function get WANG_BOSS_NOT_DIED() : String
      {
         return LangUtil.get("WANG_BOSS_NOT_DIED");
      }
      
      public static function get ITEM_GRID_NOT_SPACE() : String
      {
         return LangUtil.get("ITEM_GRID_NOT_SPACE");
      }
      
      public static function get FAMILLY_GONGXIAN_WINDOW_CAIFU() : String
      {
         return LangUtil.get("FAMILLY_GONGXIAN_WINDOW_CAIFU");
      }
      
      public static function get PERSONAL_SHOP_1Y_HEREINBEFORE_COIN() : String
      {
         return LangUtil.get("PERSONAL_SHOP_1Y_HEREINBEFORE_COIN");
      }
      
      public static function get COPY_CELL_LEVEL() : String
      {
         return LangUtil.get("COPY_CELL_LEVEL");
      }
      
      public static function get SHOP_SELL_MORE_TIP() : String
      {
         return LangUtil.get("SHOP_SELL_MORE_TIP");
      }
      
      public static function get KEYBOARD_SHORTCUT_KEY_HIDE_CHAR_NAME() : String
      {
         return LangUtil.get("KEYBOARD_SHORTCUT_KEY_HIDE_CHAR_NAME");
      }
      
      public static function get SYSTEM_CONFIG_HIDE_OTHER_CHAR_PIC_TIP() : String
      {
         return LangUtil.get("SYSTEM_CONFIG_HIDE_OTHER_CHAR_PIC_TIP");
      }
      
      public static function get ITEM_ATTR_NAME_AVD() : String
      {
         return LangUtil.get("ITEM_ATTR_NAME_AVD");
      }
      
      public static function get XIUXING_VIEW_BAR_COUNT_GREEN() : String
      {
         return LangUtil.get("XIUXING_VIEW_BAR_COUNT_GREEN");
      }
      
      public static function get TROOP_SENDED_APPLY_TIP() : String
      {
         return LangUtil.get("TROOP_SENDED_APPLY_TIP");
      }
      
      public static function get QUEST_CURRENT_MAX() : String
      {
         return LangUtil.get("QUEST_CURRENT_MAX");
      }
      
      public static function get WASH_POINT_CONFIRM_TIP1() : String
      {
         return LangUtil.get("WASH_POINT_CONFIRM_TIP1");
      }
      
      public static function get RANK_LIST_PET_OWNER() : String
      {
         return LangUtil.get("RANK_LIST_PET_OWNER");
      }
      
      public static function get START_QUSET() : String
      {
         return LangUtil.get("START_QUSET");
      }
      
      public static function get PRIZE_VIEW_DETAIL_WINDOW_TITLE() : String
      {
         return LangUtil.get("PRIZE_VIEW_DETAIL_WINDOW_TITLE");
      }
      
      public static function get FAMILLY_FLAGHELP_WINDOW_CHECKBOX() : String
      {
         return LangUtil.get("FAMILLY_FLAGHELP_WINDOW_CHECKBOX");
      }
      
      public static function get DESTROY_WINDOW_TITLE() : String
      {
         return LangUtil.get("DESTROY_WINDOW_TITLE");
      }
      
      public static function get DETAILS_TIMES_DEF() : String
      {
         return LangUtil.get("DETAILS_TIMES_DEF");
      }
      
      public static function get TROOP_ADD_BTN() : String
      {
         return LangUtil.get("TROOP_ADD_BTN");
      }
      
      public static function get CHAT_TIP_SEND_TOO_FAST() : String
      {
         return LangUtil.get("CHAT_TIP_SEND_TOO_FAST");
      }
      
      public static function get ACTIVITY_TIME_NOW() : String
      {
         return LangUtil.get("ACTIVITY_TIME_NOW");
      }
      
      public static function get PETWINDOW_TILI_DESC() : String
      {
         return LangUtil.get("PETWINDOW_TILI_DESC");
      }
      
      public static function get MENU_JINGHUA_TIP() : String
      {
         return LangUtil.get("MENU_JINGHUA_TIP");
      }
      
      public static function get EQUIP_STRENGTH_WINDOW_TITLE() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_WINDOW_TITLE");
      }
      
      public static function get MTOOTIP_USE_XUIFU_POSUI() : String
      {
         return LangUtil.get("MTOOTIP_USE_XUIFU_POSUI");
      }
      
      public static function get COMMON_ITEM_NAMES_1() : String
      {
         return LangUtil.get("COMMON_ITEM_NAMES_1");
      }
      
      public static function get COMMON_ITEM_NAMES_2() : String
      {
         return LangUtil.get("COMMON_ITEM_NAMES_2");
      }
      
      public static function get TROOP_MENU_TRADE() : String
      {
         return LangUtil.get("TROOP_MENU_TRADE");
      }
      
      public static function get MTOOTIP_USE_DUAN_ZAO_ZHI_CHUI() : String
      {
         return LangUtil.get("MTOOTIP_USE_DUAN_ZAO_ZHI_CHUI");
      }
      
      public static function get TROOP_QUIT_BUTTON() : String
      {
         return LangUtil.get("TROOP_QUIT_BUTTON");
      }
      
      public static function get GUAJI_AUTO_BATTLE_LABELS_2() : String
      {
         return LangUtil.get("GUAJI_AUTO_BATTLE_LABELS_2");
      }
      
      public static function get GUAJI_AUTO_BATTLE_LABELS_3() : String
      {
         return LangUtil.get("GUAJI_AUTO_BATTLE_LABELS_3");
      }
      
      public static function get GUAJI_AUTO_BATTLE_LABELS_4() : String
      {
         return LangUtil.get("GUAJI_AUTO_BATTLE_LABELS_4");
      }
      
      public static function get KEYBOARD_SHORTCUT_KEY_MAP() : String
      {
         return LangUtil.get("KEYBOARD_SHORTCUT_KEY_MAP");
      }
      
      public static function get GUAJI_AUTO_BATTLE_LABELS_1() : String
      {
         return LangUtil.get("GUAJI_AUTO_BATTLE_LABELS_1");
      }
      
      public static function get SHOP_BUY() : String
      {
         return LangUtil.get("SHOP_BUY");
      }
      
      public static function get RANK_WINDOW_TIP() : String
      {
         return LangUtil.get("RANK_WINDOW_TIP");
      }
      
      public static function get WASH_POINT_DESC() : String
      {
         return LangUtil.get("WASH_POINT_DESC");
      }
      
      public static function get CHAR_LOSE_GOLD() : String
      {
         return LangUtil.get("CHAR_LOSE_GOLD");
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_8_2() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_8_2");
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_8_3() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_8_3");
      }
      
      public static function get PETWINDOW_PINGJIE() : String
      {
         return LangUtil.get("PETWINDOW_PINGJIE");
      }
      
      public static function get PETLAYERTAB_TI_SHI_BUTTON_NAME() : String
      {
         return LangUtil.get("PETLAYERTAB_TI_SHI_BUTTON_NAME");
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_8_1() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_8_1");
      }
      
      public static function get PLAYER_SHOP_SALE_ARTICLE() : String
      {
         return LangUtil.get("PLAYER_SHOP_SALE_ARTICLE");
      }
      
      public static function get FUBENLING_COUNT() : String
      {
         return LangUtil.get("FUBENLING_COUNT");
      }
      
      public static function get COMMON_gaff_LEAGUER() : String
      {
         return LangUtil.get("COMMON_gaff_LEAGUER");
      }
      
      public static function get COMMON_CHARACTER() : String
      {
         return LangUtil.get("COMMON_CHARACTER");
      }
      
      public static function get TROOP_INVITE_YOU_TIP() : String
      {
         return LangUtil.get("TROOP_INVITE_YOU_TIP");
      }
      
      public static function get ACTIVITY_NAME() : String
      {
         return LangUtil.get("ACTIVITY_NAME");
      }
      
      public static function get STORAGE_MONEY() : String
      {
         return LangUtil.get("STORAGE_MONEY");
      }
      
      public static function get SONGZI_LAN() : String
      {
         return LangUtil.get("SONGZI_LAN");
      }
      
      public static function get REMITMAP_WINDOW_CHUANSONG_ITEM() : String
      {
         return LangUtil.get("REMITMAP_WINDOW_CHUANSONG_ITEM");
      }
      
      public static function get DETAILS_TIMES_MAXTP() : String
      {
         return LangUtil.get("DETAILS_TIMES_MAXTP");
      }
      
      public static function get INPUT_USERNAME() : String
      {
         return LangUtil.get("INPUT_USERNAME");
      }
      
      public static function get BAILIAN_WINDOW_JIFEN() : String
      {
         return LangUtil.get("BAILIAN_WINDOW_JIFEN");
      }
      
      public static function get VIP_BUFF_EXPIRATION() : String
      {
         return LangUtil.get("VIP_BUFF_EXPIRATION");
      }
      
      public static function get SKILL_ATTACK_TARGET() : String
      {
         return LangUtil.get("SKILL_ATTACK_TARGET");
      }
      
      public static function get PEISKILLITEMRENDERER_BEI_DONG_SKILL() : String
      {
         return LangUtil.get("PEISKILLITEMRENDERER_BEI_DONG_SKILL");
      }
      
      public static function get EQUIP_STRENGTH_DESC_TEMPLATE_3_1() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_DESC_TEMPLATE_3_1");
      }
      
      public static function get EQUIP_STRENGTH_DESC_TEMPLATE_3_2() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_DESC_TEMPLATE_3_2");
      }
      
      public static function get EQUIP_STRENGTH_DESC_TEMPLATE_3_3() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_DESC_TEMPLATE_3_3");
      }
      
      public static function get CHARACTOR_MAX_HP() : String
      {
         return LangUtil.get("CHARACTOR_MAX_HP");
      }
      
      public static function get HUO_YUE_DU() : String
      {
         return LangUtil.get("ACTIVITY");
      }
      
      public static function get SHOULIJIAN_PANEL_CURRENT_USE_JIAN() : String
      {
         return LangUtil.get("SHOULIJIAN_PANEL_CURRENT_USE_JIAN");
      }
      
      public static function get IS_NOT_ITEM_TRADE() : String
      {
         return LangUtil.get("IS_NOT_ITEM_TRADE");
      }
      
      public static function get FAMILLY__WINDOW_JIAHUI_NAME() : String
      {
         return LangUtil.get("FAMILLY__WINDOW_JIAHUI_NAME");
      }
      
      public static function get SMALL_MAP() : String
      {
         return LangUtil.get("SMALL_MAP");
      }
      
      public static function get ITEM_ATTR_NAME_MAXTP() : String
      {
         return LangUtil.get("ITEM_ATTR_NAME_MAXTP");
      }
      
      public static function get SHOULIJIAN_PANEL_KAIQI_SHIYONG_JIAN() : String
      {
         return LangUtil.get("SHOULIJIAN_PANEL_KAIQI_SHIYONG_JIAN");
      }
      
      public static function get QUEST_NOT_DISCOVER_QUEST_NAME() : String
      {
         return LangUtil.get("QUEST_NOT_DISCOVER_QUEST_NAME");
      }
      
      public static function get CASH_SHOP_INPUT_KEYWORDS() : String
      {
         return LangUtil.get("CASH_SHOP_INPUT_KEYWORDS");
      }
      
      public static function get THROUGHALLMAI_WINDOW_LI_BAMEN() : String
      {
         return LangUtil.get("THROUGHALLMAI_WINDOW_LI_BAMEN");
      }
      
      public static function get STALL_DOWN_SHELF_BUTTON_NAME() : String
      {
         return LangUtil.get("STALL_DOWN_SHELF_BUTTON_NAME");
      }
      
      public static function get PETLAYERTAB_JIN_JIE_MONEY_PROMPT() : String
      {
         return LangUtil.get("PETLAYERTAB_JIN_JIE_MONEY_PROMPT");
      }
      
      public static function get DIALOG_BTN_PRE() : String
      {
         return LangUtil.get("DIALOG_BTN_PRE");
      }
      
      public static function get OPEN_GIFT() : String
      {
         return LangUtil.get("OPEN_GIFT");
      }
      
      public static function get FAMILLY_MANAGER_GONGXIAN_MONEY_FAIL() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_GONGXIAN_MONEY_FAIL");
      }
      
      public static function get SHOULIJIAN_PANEL_TISHENG_SUDU() : String
      {
         return LangUtil.get("SHOULIJIAN_PANEL_TISHENG_SUDU");
      }
      
      public static function get MATTER_NOTICE() : String
      {
         return LangUtil.get("MATTER_NOTICE");
      }
      
      public static function get STORAGE_INTERSPACE_FULL() : String
      {
         return LangUtil.get("STORAGE_INTERSPACE_FULL");
      }
      
      public static function get FEED_BACK_TITLE() : String
      {
         return LangUtil.get("FEED_BACK_TITLE");
      }
      
      public static function get EQUIPMENT_PETEQUIP() : String
      {
         return LangUtil.get("EQUIPMENT_PETEQUIP");
      }
      
      public static function get COMMON_FONT() : String
      {
         return LangUtil.get("COMMON_FONT");
      }
      
      public static function get RANK_PET_ATK() : String
      {
         return LangUtil.get("RANK_PET_ATK");
      }
      
      public static function get BUNENG_SHIYONG() : String
      {
         return LangUtil.get("BUNENG_SHIYONG");
      }
      
      public static function get MENU_CHAIFEN() : String
      {
         return LangUtil.get("MENU_CHAIFEN");
      }
      
      public static function get SYSTEM_CONFIG_HIDE_ZHEN_PING() : String
      {
         return LangUtil.get("SYSTEM_CONFIG_HIDE_ZHEN_PING");
      }
      
      public static function get COPY_PAIHANG() : String
      {
         return LangUtil.get("COPY_PAIHANG");
      }
      
      public static function get SKILL_UPGRADE_REQ_BREATH() : String
      {
         return LangUtil.get("SKILL_UPGRADE_REQ_BREATH");
      }
      
      public static function get BAILIAN_WINDOW_TITLE() : String
      {
         return LangUtil.get("BAILIAN_WINDOW_TITLE");
      }
      
      public static function get ITMEWINDOW_DIANJUAN() : String
      {
         return LangUtil.get("ITMEWINDOW_DIANJUAN");
      }
      
      public static function get PRESET_TIMER_COUNTDOWN_ACTIVITY() : String
      {
         return LangUtil.get("PRESET_TIMER_COUNTDOWN_ACTIVITY");
      }
      
      public static function get FAMILLY_MEMBERS_OFFLINE() : String
      {
         return LangUtil.get("FAMILLY_MEMBERS_OFFLINE");
      }
      
      public static function get COPY_BUNENG_MIJUAN_JINRU() : String
      {
         return LangUtil.get("COPY_BUNENG_MIJUAN_JINRU");
      }
      
      public static function get PETSKILLRESETWINDOW_CHA_YUE() : String
      {
         return LangUtil.get("PETSKILLRESETWINDOW_CHA_YUE");
      }
      
      public static function get PETSTRONGTAB_STRONG_PET_PROP_STR() : String
      {
         return LangUtil.get("PETSTRONGTAB_STRONG_PET_PROP_STR");
      }
      
      public static function get MENU_LINGHUA() : String
      {
         return LangUtil.get("LINGHUA_WINDOW_TITLE");
      }
      
      public static function get THROUGHALLMAI_WINDOW_LABEL_3() : String
      {
         return LangUtil.get("THROUGHALLMAI_WINDOW_LABEL_3");
      }
      
      public static function get OPEN_LEVEL_GIFT() : String
      {
         return LangUtil.get("OPEN_LEVEL_GIFT");
      }
      
      public static function get PRIZE_VIEW_WINDOW_GIFT() : String
      {
         return LangUtil.get("PRIZE_VIEW_WINDOW_GIFT");
      }
      
      public static function get THROUGHALLMAI_WINDOW_LABEL_2() : String
      {
         return LangUtil.get("THROUGHALLMAI_WINDOW_LABEL_2");
      }
      
      public static function get ACTIVITY_NOT_OPEN_TEXT() : String
      {
         return LangUtil.get("ACTIVITY_NOT_OPEN_TEXT");
      }
      
      public static function get SONGZI_ZI() : String
      {
         return LangUtil.get("SONGZI_ZI");
      }
      
      public static function get DIALOG_BTN_YES() : String
      {
         return LangUtil.get("DIALOG_BTN_YES");
      }
      
      public static function get EQUIPMENT_REQ_LEVEL_NO() : String
      {
         return LangUtil.get("EQUIPMENT_REQ_LEVEL_NO");
      }
      
      public static function get LOGIN_ACCOUNT_LOGGEDIN() : String
      {
         return LangUtil.get("LOGIN_ACCOUNT_LOGGEDIN");
      }
      
      public static function get JINGMAI_SOURCE_LI_KAI_MEN() : String
      {
         return LangUtil.get("JINGMAI_SOURCE_LI_KAI_MEN");
      }
      
      public static function get TROOP_SEARCH_BTN() : String
      {
         return LangUtil.get("TROOP_SEARCH_BTN");
      }
      
      public static function get GUWAN_SHOUJI_LINGQU_AWARD() : String
      {
         return LangUtil.get("GUWAN_SHOUJI_LINGQU_AWARD");
      }
      
      public static function get SMALL_MAP_RANK_BTN_NAME() : String
      {
         return LangUtil.get("SMALL_MAP_RANK_BTN_NAME");
      }
      
      public static function get FAMILLY_MEMBERS_ONLINE() : String
      {
         return LangUtil.get("FAMILLY_MEMBERS_ONLINE");
      }
      
      public static function get PROM_ATKS() : String
      {
         return LangUtil.get("PROM_ATKS");
      }
      
      public static function get FAMILLY_MANAGER_GONGXIAN_SHU_FAIL() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_GONGXIAN_SHU_FAIL");
      }
      
      public static function get FOUND_ROAD_LIST_TITLE_FUNCTION() : String
      {
         return LangUtil.get("FOUND_ROAD_LIST_TITLE_FUNCTION");
      }
      
      public static function get TROOP_SHOW_CHAR_INFO_BTN() : String
      {
         return LangUtil.get("TROOP_SHOW_CHAR_INFO_BTN");
      }
      
      public static function get EFFOR_WINDOW_CELL_AIM() : String
      {
         return LangUtil.get("EFFOR_WINDOW_CELL_AIM");
      }
      
      public static function get EQUIPMENT_RING() : String
      {
         return LangUtil.get("EQUIPMENT_RING");
      }
      
      public static function get DIALOG_NEED_MONEY_STRING() : String
      {
         return LangUtil.get("DIALOG_NEED_MONEY_STRING");
      }
      
      public static function get PRIZE_GET_BTN() : String
      {
         return LangUtil.get("PRIZE_GET_BTN");
      }
      
      public static function get EQUIPMENT_ALREADY() : String
      {
         return LangUtil.get("EQUIPMENT_ALREADY");
      }
      
      public static function get CHENGMI_SYSTEM_MANAGER_PROMTP_3() : String
      {
         return LangUtil.get("CHENGMI_SYSTEM_MANAGER_PROMTP_3");
      }
      
      public static function get EQUIPMENT_REQ_LEVEL_OK() : String
      {
         return LangUtil.get("EQUIPMENT_REQ_LEVEL_OK");
      }
      
      public static function get MENU_KUAISUJINJIE() : String
      {
         return LangUtil.get("EQUIP_SHENGJIE_100_120");
      }
      
      public static function get POPUP_BLACK() : String
      {
         return LangUtil.get("POPUP_BLACK");
      }
      
      public static function get SEARCH_MOHU() : String
      {
         return LangUtil.get("SEARCH_MOHU");
      }
      
      public static function get CHENGMI_SYSTEM_MANAGER_PROMTP_2() : String
      {
         return LangUtil.get("CHENGMI_SYSTEM_MANAGER_PROMTP_2");
      }
      
      public static function get ENLARGE_WINDOW_TITLE_2() : String
      {
         return LangUtil.get("ENLARGE_WINDOW_TITLE_2");
      }
      
      public static function get CHONG_MAI_WINDOW_BENCI_XIAOHAO_1() : String
      {
         return LangUtil.get("CHONG_MAI_WINDOW_BENCI_XIAOHAO_1");
      }
      
      public static function get ACTIVITY_NO_NPC() : String
      {
         return LangUtil.get("ACTIVITY_NO_NPC");
      }
      
      public static function get CHENGMI_SYSTEM_MANAGER_PROMTP_1() : String
      {
         return LangUtil.get("CHENGMI_SYSTEM_MANAGER_PROMTP_1");
      }
      
      public static function get GUWAN_SHOUJI_SHOUJI() : String
      {
         return LangUtil.get("GUWAN_SHOUJI_SHOUJI");
      }
      
      public static function get CHENGMI_SYSTEM_MANAGER_PROMTP_4() : String
      {
         return LangUtil.get("CHENGMI_SYSTEM_MANAGER_PROMTP_4");
      }
      
      public static function get MTOOTIP_EXPIRATION() : String
      {
         return LangUtil.get("MTOOTIP_EXPIRATION");
      }
      
      public static function get FAMILLY_MANAGER_RENMING_ZHANGLAO() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_RENMING_ZHANGLAO");
      }
      
      public static function get CHARACTOR_MAX_MP() : String
      {
         return LangUtil.get("CHARACTOR_MAX_MP");
      }
      
      public static function get CHONG_MAI_WINDOW_BENCI_XIAOHAO_2() : String
      {
         return LangUtil.get("CHONG_MAI_WINDOW_BENCI_XIAOHAO_2");
      }
      
      public static function get QUEST_ACCEPTED() : String
      {
         return LangUtil.get("QUEST_ACCEPTED");
      }
      
      public static function get CHAR_SECOND_ATTR_MOVE_SPEED() : String
      {
         return LangUtil.get("CHAR_SECOND_ATTR_MOVE_SPEED");
      }
      
      public static function get CLICK_HIDE_CHATPANE() : String
      {
         return LangUtil.get("CLICK_HIDE_CHATPANE");
      }
      
      public static function get STALL_UPSHELF_WINDOW_MDIALOG_1() : String
      {
         return LangUtil.get("STALL_UPSHELF_WINDOW_MDIALOG_1");
      }
      
      public static function get STALL_UPSHELF_WINDOW_MDIALOG_2() : String
      {
         return LangUtil.get("STALL_UPSHELF_WINDOW_MDIALOG_2");
      }
      
      public static function get STALL_UPSHELF_WINDOW_MDIALOG_3() : String
      {
         return LangUtil.get("STALL_UPSHELF_WINDOW_MDIALOG_3");
      }
      
      public static function get STALL_UPSHELF_WINDOW_MDIALOG_4() : String
      {
         return LangUtil.get("STALL_UPSHELF_WINDOW_MDIALOG_4");
      }
      
      public static function get QIUHUN() : String
      {
         return LangUtil.get("QIUHUN");
      }
      
      public static function get EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES_1() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES_1");
      }
      
      public static function get EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES_2() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES_2");
      }
      
      public static function get TROOP_NEAR_REFRESH_BTN() : String
      {
         return LangUtil.get("TROOP_NEAR_REFRESH_BTN");
      }
      
      public static function get EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES_4() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES_4");
      }
      
      public static function get JINGMAI_SOURCE_JING_MEN() : String
      {
         return LangUtil.get("JINGMAI_SOURCE_JING_MEN");
      }
      
      public static function get ENLARGE_ALTER_QUEST() : String
      {
         return LangUtil.get("ENLARGE_ALTER_QUEST");
      }
      
      public static function get EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES_3() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES_3");
      }
      
      public static function get REMITCOPY_REQ_LEVEL() : String
      {
         return LangUtil.get("REMITCOPY_REQ_LEVEL");
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_4_1() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_4_1");
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_4_2() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_4_2");
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_4_3() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_4_3");
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_4_4() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_4_4");
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_4_5() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_4_5");
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_4_6() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_4_6");
      }
      
      public static function get DIANJUAN_INFO() : String
      {
         return LangUtil.get("DIANJUAN_INFO");
      }
      
      public static function get QUEST_BRIEF() : String
      {
         return LangUtil.get("QUEST_BRIEF");
      }
      
      public static function get COLLECTION() : String
      {
         return LangUtil.get("COLLECTION");
      }
      
      public static function get EQUIP_STONE_TAB_NAMES_1() : String
      {
         return LangUtil.get("EQUIP_STONE_TAB_NAMES_1");
      }
      
      public static function get EQUIP_STONE_TAB_NAMES_2() : String
      {
         return LangUtil.get("EQUIP_STONE_TAB_NAMES_2");
      }
      
      public static function get EQUIP_STONE_TAB_NAMES_3() : String
      {
         return LangUtil.get("EQUIP_STONE_TAB_NAMES_3");
      }
      
      public static function get EQUIP_STONE_LUCKY_DESC() : String
      {
         return LangUtil.get("EQUIP_STONE_LUCKY_DESC");
      }
      
      public static function get TYPE_CN_CONTENT() : Array
      {
         return [TYPE_CN_CONTENT_1,TYPE_CN_CONTENT_2,TYPE_CN_CONTENT_3,TYPE_CN_CONTENT_4,TYPE_CN_CONTENT_5,TYPE_CN_CONTENT_6,TYPE_CN_CONTENT_7,TYPE_CN_CONTENT_8,"",TYPE_CN_CONTENT_9];
      }
      
      public static function get FEED_BACK_TIP() : String
      {
         return LangUtil.get("FEED_BACK_TIP");
      }
      
      public static function get EQUIP_STONE_TEXTS() : Array
      {
         return [EQUIP_STONE_TEXTS_1,EQUIP_STONE_TEXTS_2,EQUIP_STONE_TEXTS_3,EQUIP_STONE_TEXTS_4,EQUIP_STONE_TEXTS_5];
      }
      
      public static function get EQUIP_STONE_CARRY_WINDOW_ITEM_NAMES_1() : String
      {
         return LangUtil.get("EQUIP_STONE_CARRY_WINDOW_ITEM_NAMES_1");
      }
      
      public static function get EQUIP_STONE_CARRY_WINDOW_ITEM_NAMES_2() : String
      {
         return LangUtil.get("EQUIP_STONE_CARRY_WINDOW_ITEM_NAMES_2");
      }
      
      public static function get GUAJI_AUTO_BATTLE_LABELS() : Array
      {
         return [GUAJI_AUTO_BATTLE_LABELS_1,GUAJI_AUTO_BATTLE_LABELS_2,GUAJI_AUTO_BATTLE_LABELS_3,GUAJI_AUTO_BATTLE_LABELS_4];
      }
      
      public static function get LOGIN_ACCOUNT_ERROE() : String
      {
         return LangUtil.get("LOGIN_ACCOUNT_ERROE");
      }
      
      public static function get ACTIVITY_COPY_LIST_HEADER() : Array
      {
         return [{
            "width":95,
            "title":ACTIVITY_COPY_LIST_HEADER_TITLE_1
         },{
            "width":150,
            "title":ACTIVITY_COPY_LIST_HEADER_TITLE_2
         },{
            "width":80,
            "title":ACTIVITY_COPY_LIST_HEADER_TITLE_3
         },{
            "width":105,
            "title":ACTIVITY_COPY_LIST_HEADER_TITLE_4
         },{
            "width":130,
            "title":ACTIVITY_COPY_LIST_HEADER_TITLE_5
         }];
      }
      
      public static function get CHAT_BTN_CHANNEL_TIP() : String
      {
         return LangUtil.get("CHAT_BTN_CHANNEL_TIP");
      }
      
      public static function get XIUXING_VIEW_BAR_COOLING_COUNTDOWN() : String
      {
         return LangUtil.get("XIUXING_VIEW_BAR_COOLING_COUNTDOWN");
      }
      
      public static function get UNION_QUITE_SORRY_NOT_COIN_YOU() : String
      {
         return LangUtil.get("UNION_QUITE_SORRY_NOT_COIN_YOU");
      }
      
      public static function get BUYEQP_WINDOW_UNIT() : String
      {
         return LangUtil.get("BUYEQP_WINDOW_UNIT");
      }
      
      public static function get EQUIPMENT_STRENGTH_ADD() : String
      {
         return LangUtil.get("EQUIPMENT_STRENGTH_ADD");
      }
      
      public static function get JOB_LIGHTING_NAME() : String
      {
         return LangUtil.get("JOB_LIGHTING_NAME");
      }
      
      public static function get FAMILLY_FLAG_WINDOW_COUNT() : String
      {
         return LangUtil.get("FAMILLY_FLAG_WINDOW_COUNT");
      }
      
      public static function get QUEST_TRACKER_ITME_RENDERER_YUEHUAN() : String
      {
         return LangUtil.get("QUEST_TRACKER_ITME_RENDERER_YUEHUAN");
      }
      
      public static function get LOGIN_ACCOUNT_ERROR() : String
      {
         return LangUtil.get("LOGIN_ACCOUNT_ERROR");
      }
      
      public static function get QUEST_DIALOG_JINXINGZHONG() : String
      {
         return LangUtil.get("QUEST_DIALOG_JINXINGZHONG");
      }
      
      public static function get QUANTI_MODE() : String
      {
         return LangUtil.get("QUANTI_MODE");
      }
      
      public static function get FAMILLY_MANAGER_RENMING_FU_ZUZHANG() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_RENMING_FU_ZUZHANG");
      }
      
      public static function get MENU_PRACTISE_BTN_TIP_TEXT() : Array
      {
         return [MENU_PRACTISE_BTN_TIP_TEXT_1,MENU_PRACTISE_BTN_TIP_TEXT_2,MENU_PRACTISE_BTN_TIP_TEXT_3,MENU_PRACTISE_BTN_TIP_TEXT_4];
      }
      
      public static function get GUAJI_COLLECT_GOODS_LABELS() : Array
      {
         return [GUAJI_COLLECT_GOODS_LABELS_1,GUAJI_COLLECT_GOODS_LABELS_2,GUAJI_COLLECT_GOODS_LABELS_3,GUAJI_COLLECT_GOODS_LABELS_4,GUAJI_COLLECT_GOODS_LABELS_5];
      }
      
      public static function get QUEST_DIALOG_RIHUAN() : String
      {
         return LangUtil.get("QUEST_DIALOG_RIHUAN");
      }
      
      public static function get PVPBTN_ALL() : String
      {
         return LangUtil.get("PVPBTN_ALL");
      }
      
      public static function get FUBENLING_COUNT2() : String
      {
         return LangUtil.get("FUBENLING_COUNT2");
      }
      
      public static function get NOTICE_WINDOW_SAY() : String
      {
         return LangUtil.get("NOTICE_WINDOW_SAY");
      }
      
      public static function get DRAW_AUTOMAIDTIC_AWARD() : String
      {
         return LangUtil.get("DRAW_AUTOMAIDTIC_AWARD");
      }
      
      public static function get STORAGE_CONFIRM_TAKE_OUT_TIP() : String
      {
         return LangUtil.get("STORAGE_CONFIRM_TAKE_OUT_TIP");
      }
      
      public static function get NOTICE() : String
      {
         return LangUtil.get("NOTICE");
      }
      
      public static function get KEYBOARD_SHORTCUT_KEY_PAI_HANG() : String
      {
         return LangUtil.get("KEYBOARD_SHORTCUT_KEY_PAI_HANG");
      }
      
      public static function get TROOP_INVITE_BUTTON() : String
      {
         return LangUtil.get("TROOP_INVITE_BUTTON");
      }
      
      public static function get WASH_POINT_GET_LABEL() : String
      {
         return LangUtil.get("WASH_POINT_GET_LABEL");
      }
      
      public static function get FAMILLY_FLAG_WINDOW_BLOOD_TIP() : String
      {
         return LangUtil.get("FAMILLY_FLAG_WINDOW_BLOOD_TIP");
      }
      
      public static function get PRIZE_UPGRADEPANE_CELL_LIBAO() : String
      {
         return LangUtil.get("PRIZE_UPGRADEPANE_CELL_LIBAO");
      }
      
      public static function get PETFAITHTAB_HUI_FU_BUTTON_NAME() : String
      {
         return LangUtil.get("PETFAITHTAB_HUI_FU_BUTTON_NAME");
      }
      
      public static function get PACK_YUANBAO() : String
      {
         return LangUtil.get("PACK_YUANBAO");
      }
      
      public static function get REQUIRE_QUSET_MINIMUM() : String
      {
         return LangUtil.get("REQUIRE_QUSET_MINIMUM");
      }
      
      public static function get FAMILLY_MANAGER_JUJUE_NI_RUAU() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_JUJUE_NI_RUAU");
      }
      
      public static function get REMITMAP_WINDOW_MAP_NAME() : String
      {
         return LangUtil.get("REMITMAP_WINDOW_MAP_NAME");
      }
      
      public static function get FAMILLY_MEMBERS_ZHANCHANG_SHENGWANG() : String
      {
         return LangUtil.get("FAMILLY_MEMBERS_ZHANCHANG_SHENGWANG");
      }
      
      public static function get FAMILLY_MEMBERS_WINDOW_TITLE() : String
      {
         return LangUtil.get("FAMILLY_MEMBERS_WINDOW_TITLE");
      }
      
      public static function get STORAGE_INPUT_DEPOSIT_SUM() : String
      {
         return LangUtil.get("STORAGE_INPUT_DEPOSIT_SUM");
      }
      
      public static function get FAMILLY_MANAGER_GONGXIAN_MONEY_SUCCESS() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_GONGXIAN_MONEY_SUCCESS");
      }
      
      public static function get SHOU_LI_JIAN_TISHENG_WINDOW_LEVEL() : String
      {
         return LangUtil.get("SHOU_LI_JIAN_TISHENG_WINDOW_LEVEL");
      }
      
      public static function get TROOP_MEMBER_COUNT_IS_MAX() : String
      {
         return LangUtil.get("TROOP_MEMBER_COUNT_IS_MAX");
      }
      
      public static function get ACTIVITY_CHECKBOX_TEXT() : String
      {
         return LangUtil.get("ACTIVITY_CHECKBOX_TEXT");
      }
      
      public static function get FAMILLY_MANAGER_HANHE_JIAZU_ZUZHANG() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_HANHE_JIAZU_ZUZHANG");
      }
      
      public static function get PRIZE_ONLINE_TIP() : String
      {
         return LangUtil.get("PRIZE_ONLINE_TIP");
      }
      
      public static function get FRIEND_BLACK() : String
      {
         return LangUtil.get("FRIEND_BLACK");
      }
      
      public static function get DAILY_QUEST() : String
      {
         return LangUtil.get("DAILY_QUEST");
      }
      
      public static function get EQUIPMENT_CAPE() : String
      {
         return LangUtil.get("EQUIPMENT_CAPE");
      }
      
      public static function get REMITMAP_WINDOW_MOB_LEVEL() : String
      {
         return LangUtil.get("REMITMAP_WINDOW_MOB_LEVEL");
      }
      
      public static function get PETLAYERTAB_CURRENT_PET_DESC_2() : String
      {
         return LangUtil.get("PETLAYERTAB_CURRENT_PET_DESC_2");
      }
      
      public static function get STALL_LIST_WINDOW_QUICK_SEARCH() : String
      {
         return LangUtil.get("STALL_LIST_WINDOW_QUICK_SEARCH");
      }
      
      public static function get FAMILLY_MANAGER_BUNENG_TANHE_ZIJI() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_BUNENG_TANHE_ZIJI");
      }
      
      public static function get TROOP_REFUSE_APPLY_TIP() : String
      {
         return LangUtil.get("TROOP_REFUSE_APPLY_TIP");
      }
      
      public static function get COMMON_ELSE() : String
      {
         return LangUtil.get("COMMON_ELSE");
      }
      
      public static function get FAMILLY_MANAGER_NI_QUEDING_CHANRANG() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_NI_QUEDING_CHANRANG");
      }
      
      public static function get TROOP_INVITE_JOIN() : String
      {
         return LangUtil.get("TROOP_INVITE_JOIN");
      }
      
      public static function get PETWINDOW_JIANSHENQIANLI() : String
      {
         return LangUtil.get("PETWINDOW_JIANSHENQIANLI");
      }
      
      public static function get COPY_CELL_NAME() : String
      {
         return LangUtil.get("COPY_CELL_NAME");
      }
      
      public static function get MENU_CHONGZHI() : String
      {
         return LangUtil.get("MENU_CHONGZHI");
      }
      
      public static function get MENU_KAIGUANG() : String
      {
         return LangUtil.get("KAIGUANG_WINDOW_TITLE");
      }
      
      public static function get PETLAYERTAB_CURRENT_PET_DESC_1() : String
      {
         return LangUtil.get("PETLAYERTAB_CURRENT_PET_DESC_1");
      }
      
      public static function get SHUANGXIU_WINDOW_TITLE() : String
      {
         return LangUtil.get("SHUANGXIU_WINDOW_TITLE");
      }
      
      public static function get SHOPWINDOW_TITLE() : String
      {
         return LangUtil.get("SHOPWINDOW_TITLE");
      }
      
      public static function get SHOU_LI_JIAN_TI_SHENG_PROMPT_STR() : String
      {
         return LangUtil.get("SHOU_LI_JIAN_TI_SHENG_PROMPT_STR");
      }
      
      public static function get JINGMAI_SOURCE_HUN_JING_MEN_2() : String
      {
         return LangUtil.get("JINGMAI_SOURCE_HUN_JING_MEN_2");
      }
      
      public static function get MTOOTIP_SPECIAL_ARRT() : String
      {
         return LangUtil.get("MTOOTIP_SPECIAL_ARRT");
      }
      
      public static function get CHATPANE_BTN_TIP_TEXT_1() : String
      {
         return LangUtil.get("CHATPANE_BTN_TIP_TEXT_1");
      }
      
      public static function get CHATPANE_BTN_TIP_TEXT_2() : String
      {
         return LangUtil.get("CHATPANE_BTN_TIP_TEXT_2");
      }
      
      public static function get CHATPANE_BTN_TIP_TEXT_3() : String
      {
         return LangUtil.get("CHATPANE_BTN_TIP_TEXT_3");
      }
      
      public static function get CHATPANE_BTN_TIP_TEXT_4() : String
      {
         return LangUtil.get("CHATPANE_BTN_TIP_TEXT_4");
      }
      
      public static function get CHATPANE_BTN_TIP_TEXT_5() : String
      {
         return LangUtil.get("CHATPANE_BTN_TIP_TEXT_5");
      }
      
      public static function get CHATPANE_BTN_TIP_TEXT_6() : String
      {
         return LangUtil.get("CHATPANE_BTN_TIP_TEXT_6");
      }
      
      public static function get SKILL_TAB_BTN_TEXTS() : Array
      {
         return [SKILL_TAB_BTN_TEXTS_1,SKILL_TAB_BTN_TEXTS_2,SKILL_TAB_BTN_TEXTS_4,SKILL_TAB_BTN_TEXTS_3,SKILL_TAB_BTN_TEXTS_5];
      }
      
      public static function get KEYBOARD_SHORTCUT_KEY_GUA_JI() : String
      {
         return LangUtil.get("KEYBOARD_SHORTCUT_KEY_GUA_JI");
      }
      
      public static function get TROOP_KICK_BTN() : String
      {
         return LangUtil.get("TROOP_KICK_BTN");
      }
      
      public static function get PETWINDOW_CHANGE_NAME() : String
      {
         return LangUtil.get("PETWINDOW_CHANGE_NAME");
      }
      
      public static function get SMALL_MAP_VOICE_TIP() : String
      {
         return LangUtil.get("SMALL_MAP_VOICE_TIP");
      }
      
      public static function get FAMILLY_FLAG_WINDOW_XIAOHAO_JINBI() : String
      {
         return LangUtil.get("FAMILLY_FLAG_WINDOW_XIAOHAO_JINBI");
      }
      
      public static function get EQUIP_STONE_EXTIRPATE_DESCS_1() : String
      {
         return LangUtil.get("EQUIP_STONE_EXTIRPATE_DESCS_1");
      }
      
      public static function get EQUIP_STONE_EXTIRPATE_DESCS_2() : String
      {
         return LangUtil.get("EQUIP_STONE_EXTIRPATE_DESCS_2");
      }
      
      public static function get TROOP_MANIFESTO() : String
      {
         return LangUtil.get("TROOP_MANIFESTO");
      }
      
      public static function get ON_LINE_PLAYER() : String
      {
         return LangUtil.get("ON_LINE_PLAYER");
      }
      
      public static function get TROOP_APPLY_TIP() : String
      {
         return LangUtil.get("TROOP_APPLY_TIP");
      }
      
      public static function get BANGPAI() : String
      {
         return LangUtil.get("BANGPAI");
      }
      
      public static function get CHAR_LEVEL_UP_MSG() : String
      {
         return LangUtil.get("CHAR_LEVEL_UP_MSG");
      }
      
      public static function get GUILD_REGALIA_OPTION_TYPES() : Array
      {
         return [GUILD_REGALIA_OPTION_TYPES_1,GUILD_REGALIA_OPTION_TYPES_2,GUILD_REGALIA_OPTION_TYPES_3,GUILD_REGALIA_OPTION_TYPES_4];
      }
      
      public static function get QUEST_ACCEPTED_QUEST() : String
      {
         return LangUtil.get("QUEST_ACCEPTED_QUEST");
      }
      
      public static function get PETSTRONGTAB_CURRENT_PET_QIANLI() : String
      {
         return LangUtil.get("PETSTRONGTAB_CURRENT_PET_QIANLI");
      }
      
      public static function get QUEST_TRACKER_ITME_RENDERER_JIANGDI_NANDU() : String
      {
         return LangUtil.get("QUEST_TRACKER_ITME_RENDERER_JIANGDI_NANDU");
      }
      
      public static function get EXALT_DIFFICULTY_QUSET() : String
      {
         return LangUtil.get("EXALT_DIFFICULTY_QUSET");
      }
      
      public static function get JINGMAI_SOURCE_HUN_SI_MEN() : String
      {
         return LangUtil.get("JINGMAI_SOURCE_HUN_SI_MEN");
      }
      
      public static function get GUAJI_COLLECT_SETTING() : String
      {
         return LangUtil.get("GUAJI_COLLECT_SETTING");
      }
      
      public static function get PERSONAL_SHOP_YI_HEREINBEFORE_NUMBER() : String
      {
         return LangUtil.get("PERSONAL_SHOP_YI_HEREINBEFORE_NUMBER");
      }
      
      public static function get ACTIVITY_TAB_BTNS() : Array
      {
         return [ACTIVITY_TAB_BTNS_1,ACTIVITY_TAB_BTNS_4,ACTIVITY_TAB_BTNS_2,ACTIVITY_TAB_BTNS_3];
      }
      
      public static function get EQUIPMENT_EQUIP_HZ() : String
      {
         return LangUtil.get("EQUIPMENT_EQUIP_HZ");
      }
      
      public static function get TRADE_COMEINTO_ITEM() : String
      {
         return LangUtil.get("TRADE_COMEINTO_ITEM");
      }
      
      public static function get FRIEND_SHANCHU_ZUIJIN_LIANXIREN() : String
      {
         return LangUtil.get("FRIEND_SHANCHU_ZUIJIN_LIANXIREN");
      }
      
      public static function get EQUIPMENT_INCLUK() : String
      {
         return LangUtil.get("EQUIPMENT_INCLUK");
      }
      
      public static function get FAMILLY_MANAGER_SORRY_FAIL() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_SORRY_FAIL");
      }
      
      public static function get SYSTEM_CONFIG() : String
      {
         return LangUtil.get("SYSTEM_CONFIG");
      }
      
      public static function get EQUIP_UPGRADE_WINDOW_TITLE() : String
      {
         return LangUtil.get("EQUIP_UPGRADE_WINDOW_TITLE");
      }
      
      public static function get EQUIP_STONE_EXTIRPATE_DESCS_3() : String
      {
         return LangUtil.get("EQUIP_STONE_EXTIRPATE_DESCS_3");
      }
      
      public static function get PETWINDOW_XUNYANG_TIP() : String
      {
         return LangUtil.get("PETWINDOW_XUNYANG_TIP");
      }
      
      public static function get FRIEND_ADD() : String
      {
         return LangUtil.get("FRIEND_ADD");
      }
      
      public static function get CHARACTOR_FAMILY() : String
      {
         return LangUtil.get("CHARACTOR_FAMILY");
      }
      
      public static function get GUAJI_SETTING_WINDOW_TITLE() : String
      {
         return LangUtil.get("GUAJI_SETTING_WINDOW_TITLE");
      }
      
      public static function get FAMILLY_WINDOW_JIAZU_RENSHU() : String
      {
         return LangUtil.get("FAMILLY_WINDOW_JIAZU_RENSHU");
      }
      
      public static function get EQUIPMENT_INCDEX() : String
      {
         return LangUtil.get("EQUIPMENT_INCDEX");
      }
      
      public static function get MENU_POSUIXIUFU() : String
      {
         return LangUtil.get("MENU_POSUIXIUFU");
      }
      
      public static function get SELECT_GIFT_WINDOW_TITLE() : String
      {
         return LangUtil.get("SELECT_GIFT_WINDOW_TITLE");
      }
      
      public static function get SHOULIJIAN_PANEL_ATTACK_COUNT() : String
      {
         return LangUtil.get("SHOULIJIAN_PANEL_ATTACK_COUNT");
      }
      
      public static function get CHARACTOR_BTN_TROOP() : String
      {
         return LangUtil.get("CHARACTOR_BTN_TROOP");
      }
      
      public static function get KEYBOARD_SHORTCUT_KEY_BI_GUAN() : String
      {
         return LangUtil.get("KEYBOARD_SHORTCUT_KEY_BI_GUAN");
      }
      
      public static function get MENDETC_WINDOW_SAY() : String
      {
         return LangUtil.get("MENDETC_WINDOW_SAY");
      }
      
      public static function get BIGUAN_SHUANGBEI() : String
      {
         return LangUtil.get("BIGUAN_SHUANGBEI");
      }
      
      public static function get PERSONAL_SHOP_SELL_ITEM_ALL() : String
      {
         return LangUtil.get("PERSONAL_SHOP_SELL_ITEM_ALL");
      }
      
      public static function get BUXUYAO_XIULI() : String
      {
         return LangUtil.get("BUXUYAO_XIULI");
      }
      
      public static function get QUEST_DIALOG_ZHUXIAN() : String
      {
         return LangUtil.get("QUEST_DIALOG_ZHUXIAN");
      }
      
      public static function get REMITCOPY_DUIZHANG() : String
      {
         return LangUtil.get("REMITCOPY_DUIZHANG");
      }
      
      public static function get QUEST_ITEMHAND_PETCELL() : String
      {
         return LangUtil.get("QUEST_ITEMHAND_PETCELL");
      }
      
      public static function get CHAR_POINT_TIP() : String
      {
         return LangUtil.get("CHAR_POINT_TIP");
      }
      
      public static function get GUAJI_AUTO_BATTLE_TIME_LABEL() : String
      {
         return LangUtil.get("GUAJI_AUTO_BATTLE_TIME_LABEL");
      }
      
      public static function get COPY_FINISH_WINDOW_SECOND() : String
      {
         return LangUtil.get("COPY_FINISH_WINDOW_SECOND");
      }
      
      public static function get SKILL_TOOLTIP_REQ_MAI() : String
      {
         return LangUtil.get("SKILL_TOOLTIP_REQ_MAI");
      }
      
      public static function get DEFFOR_DESINATION_REFURBISH() : String
      {
         return LangUtil.get("DEFFOR_DESINATION_REFURBISH");
      }
      
      public static function get INPUT_PASSWORD() : String
      {
         return LangUtil.get("INPUT_PASSWORD");
      }
      
      public static function get CHAT_UIIL_YOU_SAY() : String
      {
         return LangUtil.get("CHAT_UIIL_YOU_SAY");
      }
      
      public static function get SKILL_TOOLTIP_UPGRADE() : String
      {
         return LangUtil.get("SKILL_TOOLTIP_UPGRADE");
      }
      
      public static function get SYSTEM_CONFIG_HIDE_OTHER_MO_FA_TEXIAO() : String
      {
         return LangUtil.get("SYSTEM_CONFIG_HIDE_OTHER_MO_FA_TEXIAO");
      }
      
      public static function get FAMILLY_CREATE_INPUT_FAMILLY_NOTICE() : String
      {
         return LangUtil.get("FAMILLY_CREATE_INPUT_FAMILLY_NOTICE");
      }
      
      public static function get RELIVE_TITLE() : String
      {
         return LangUtil.get("RELIVE_TITLE");
      }
      
      public static function get JINGMAI_SOURCE_LI_XIU_MEN() : String
      {
         return LangUtil.get("JINGMAI_SOURCE_LI_XIU_MEN");
      }
      
      public static function get DEFFOR_DESINATION_WIN() : String
      {
         return LangUtil.get("DEFFOR_DESINATION_WIN");
      }
      
      public static function get PROM_MAXHP_GET() : String
      {
         return LangUtil.get("PROM_MAXHP_GET");
      }
      
      public static function get SWITCH_SKIN() : String
      {
         return LangUtil.get("SWITCH_SKIN");
      }
      
      public static function get MTOOTIP_INNATENESS() : String
      {
         return LangUtil.get("MTOOTIP_INNATENESS");
      }
      
      public static function get FAMILLY_CREATE_WINDOW_TITLE() : String
      {
         return LangUtil.get("FAMILLY_CREATE_WINDOW_TITLE");
      }
      
      public static function get SORRY_DEFICIENCY_LEVEL() : String
      {
         return LangUtil.get("SORRY_DEFICIENCY_LEVEL");
      }
      
      public static function get DEFFOR_DESINATION_TYPE_BTN1() : String
      {
         return LangUtil.get("DEFFOR_DESINATION_TYPE_BTN1");
      }
      
      public static function get DEFFOR_DESINATION_TYPE_BTN2() : String
      {
         return LangUtil.get("DEFFOR_DESINATION_TYPE_BTN2");
      }
      
      public static function get DEFFOR_DESINATION_TYPE_BTN3() : String
      {
         return LangUtil.get("DEFFOR_DESINATION_TYPE_BTN3");
      }
      
      public static function get DEFFOR_DESINATION_TYPE_BTN4() : String
      {
         return LangUtil.get("DEFFOR_DESINATION_TYPE_BTN4");
      }
      
      public static function get DEFFOR_DESINATION_TYPE_BTN5() : String
      {
         return LangUtil.get("DEFFOR_DESINATION_TYPE_BTN5");
      }
      
      public static function get FAMILLY_MANAGER_YAOQING_RUZU() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_YAOQING_RUZU");
      }
      
      public static function get CHAT_BTN_FACE_TIP() : String
      {
         return LangUtil.get("CHAT_BTN_FACE_TIP");
      }
      
      public static function get END_PRESET_TIMER_ACTIVITY() : String
      {
         return LangUtil.get("END_PRESET_TIMER_ACTIVITY");
      }
      
      public static function get REMITCOPY_ACCEDE_CARRY() : String
      {
         return LangUtil.get("REMITCOPY_ACCEDE_CARRY");
      }
      
      public static function get BIGUAN_SHOUYI() : String
      {
         return LangUtil.get("BIGUAN_SHOUYI");
      }
      
      public static function get LINGQU_SHOUYI_TITLE() : String
      {
         return LangUtil.get("LINGQU_SHOUYI_TITLE");
      }
      
      public static function get GUAJI_AUTO_SKILL_LABEL() : String
      {
         return LangUtil.get("GUAJI_AUTO_SKILL_LABEL");
      }
      
      public static function get FRIEND_GIFD_TITLE_1() : String
      {
         return LangUtil.get("FRIEND_GIFD_TITLE_1");
      }
      
      public static function get TROOP_MENU_STALL() : String
      {
         return LangUtil.get("TROOP_MENU_STALL");
      }
      
      public static function get DEFFOR_DESINATION_YIHUO_CHENGJIU() : String
      {
         return LangUtil.get("DEFFOR_DESINATION_YIHUO_CHENGJIU");
      }
      
      public static function get FAMILLY_CREATE_INPUT_FAMILLY_EMBLEM() : String
      {
         return LangUtil.get("FAMILLY_CREATE_INPUT_FAMILLY_EMBLEM");
      }
      
      public static function get CHONG_MAI_WINDOW_SORRY_JINGHUA_BUGOU() : String
      {
         return LangUtil.get("CHONG_MAI_WINDOW_SORRY_JINGHUA_BUGOU");
      }
      
      public static function get FRIEND_GIFD_TITLE_2() : String
      {
         return LangUtil.get("FRIEND_GIFD_TITLE_2");
      }
      
      public static function get ZUGONGMONEY_WINDOW_GONGXIAN_DUOSHAO() : String
      {
         return LangUtil.get("ZUGONGMONEY_WINDOW_GONGXIAN_DUOSHAO");
      }
      
      public static function get CHAR_MINUS_ALL_POINT_TIP() : String
      {
         return LangUtil.get("CHAR_MINUS_ALL_POINT_TIP");
      }
      
      public static function get SKILL_STUDY_REQ_ITEM() : String
      {
         return LangUtil.get("SKILL_STUDY_REQ_ITEM");
      }
      
      public static function get GATEINFO_GATE_SAY() : String
      {
         return LangUtil.get("GATEINFO_GATE_SAY");
      }
      
      public static function get PRIZE_VIEW_DESC() : String
      {
         return LangUtil.get("PRIZE_VIEW_DESC");
      }
      
      public static function get SPEAKER() : String
      {
         return LangUtil.get("SPEAKER");
      }
      
      public static function get JINGMAI_SOURCE_LI_SHENG_MEN() : String
      {
         return LangUtil.get("JINGMAI_SOURCE_LI_SHENG_MEN");
      }
      
      public static function get SORRY_DEFICIENCY_COIN_AND_LEVEL() : String
      {
         return LangUtil.get("SORRY_DEFICIENCY_COIN_AND_LEVEL");
      }
      
      public static function get FAMILLY_FLAG_WINDOW_NAME() : String
      {
         return LangUtil.get("FAMILLY_FLAG_WINDOW_NAME");
      }
      
      public static function get CHARACTOR_DEF() : String
      {
         return LangUtil.get("CHARACTOR_DEF");
      }
      
      public static function get JINGMAI_SOURCE_LI_DU_MEN() : String
      {
         return LangUtil.get("JINGMAI_SOURCE_LI_DU_MEN");
      }
      
      public static function get GUA_JI() : String
      {
         return LangUtil.get("GUA_JI");
      }
      
      public static function get PETLAYERTAB_KAS_SHI_TI_SHI_BUTTON_NAME() : String
      {
         return LangUtil.get("PETLAYERTAB_KAS_SHI_TI_SHI_BUTTON_NAME");
      }
      
      public static function get COMMON_SHAIKH_ASSISTANT() : String
      {
         return LangUtil.get("COMMON_SHAIKH_ASSISTANT");
      }
      
      public static function get PROM_SYSTEM() : String
      {
         return LangUtil.get("PROM_SYSTEM");
      }
      
      public static function get GUWAN_SHOUJI_WANCHENG() : String
      {
         return LangUtil.get("GUWAN_SHOUJI_WANCHENG");
      }
      
      public static function get PRIZE() : String
      {
         return LangUtil.get("PRIZE");
      }
      
      public static function get HEPING_MODE() : String
      {
         return LangUtil.get("HEPING_MODE");
      }
      
      public static function get ITEM_CHAIFEN() : String
      {
         return LangUtil.get("ITEM_CHAIFEN");
      }
      
      public static function get DISTIL_ZQ_MAX() : String
      {
         return LangUtil.get("DISTIL_ZQ_MAX");
      }
      
      public static function get CHAR_TAB_BTN_1() : String
      {
         return LangUtil.get("CHAR_TAB_BTN_1");
      }
      
      public static function get CHAR_TAB_BTN_2() : String
      {
         return LangUtil.get("CHAR_TAB_BTN_2");
      }
      
      public static function get CHAR_TAB_BTN_3() : String
      {
         return LangUtil.get("CHAR_TAB_BTN_3");
      }
      
      public static function get CHAR_TAB_BTN_4() : String
      {
         return LangUtil.get("CHAR_TAB_BTN_4");
      }
      
      public static function get CHAR_TAB_BTN_5() : String
      {
         return LangUtil.get("CHAR_TAB_BTN_5");
      }
      
      public static function get GUAJI_COLLECT_GOODS_LABELS_5() : String
      {
         return LangUtil.get("GUAJI_COLLECT_GOODS_LABELS_5");
      }
      
      public static function get ITEM_JOB_NO_FIT() : String
      {
         return LangUtil.get("ITEM_JOB_NO_FIT");
      }
      
      public static function get GUAJI_COLLECT_GOODS_LABELS_1() : String
      {
         return LangUtil.get("GUAJI_COLLECT_GOODS_LABELS_1");
      }
      
      public static function get SKILL_TOTAL_SKILL_TIP() : String
      {
         return LangUtil.get("SKILL_TOTAL_SKILL_TIP");
      }
      
      public static function get GUAJI_COLLECT_GOODS_LABELS_3() : String
      {
         return LangUtil.get("GUAJI_COLLECT_GOODS_LABELS_3");
      }
      
      public static function get GUAJI_COLLECT_GOODS_LABELS_4() : String
      {
         return LangUtil.get("GUAJI_COLLECT_GOODS_LABELS_4");
      }
      
      public static function get EQUIPMENT_CONSOLIDATE_COUNT() : String
      {
         return LangUtil.get("EQUIPMENT_CONSOLIDATE_COUNT");
      }
      
      public static function get PRIZE_ONLINE_LAST_GET_PRIZE_STR() : String
      {
         return LangUtil.get("PRIZE_ONLINE_LAST_GET_PRIZE_STR");
      }
      
      public static function get REMITCOPY_EVERY_DAY_COUNT() : String
      {
         return LangUtil.get("REMITCOPY_EVERY_DAY_COUNT");
      }
      
      public static function get PERSONAL_SHOP_SORRY_SHOP_FULL() : String
      {
         return LangUtil.get("PERSONAL_SHOP_SORRY_SHOP_FULL");
      }
      
      public static function get FAMILLY_LIST_WINDOW_TITLE() : String
      {
         return LangUtil.get("FAMILLY_LIST_WINDOW_TITLE");
      }
      
      public static function get FAMILLY_FLAG_WINDOW_TITLE() : String
      {
         return LangUtil.get("FAMILLY_FLAG_WINDOW_TITLE");
      }
      
      public static function get FOUND_ROAD_LIST_TITLE_NAME() : String
      {
         return LangUtil.get("FOUND_ROAD_LIST_TITLE_NAME");
      }
      
      public static function get LINGQU_SHOUYI_SORRY_XIUXINGFU() : String
      {
         return LangUtil.get("LINGQU_SHOUYI_SORRY_XIUXINGFU");
      }
      
      public static function get FAMILLY_MANAGER_RENMING_GUWEN() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_RENMING_GUWEN");
      }
      
      public static function get FRIEND_TAB_LINKMAN() : String
      {
         return LangUtil.get("FRIEND_TAB_LINKMAN");
      }
      
      public static function get PETWINDOW_CHUZHAN_TIP() : String
      {
         return LangUtil.get("PETWINDOW_CHUZHAN_TIP");
      }
      
      public static function insertBlankChar(param1:String, param2:int, param3:int) : String
      {
         var _loc4_:* = "";
         var _loc5_:int = 0;
         while(_loc5_ < param3)
         {
            _loc4_ += " ";
            _loc5_++;
         }
         return param1.substring(0,param2) + _loc4_ + param1.substring(param2,param1.length);
      }
      
      public static function get PETWINDOW_CHANGE_NAME_PROMPT() : String
      {
         return LangUtil.get("PETWINDOW_CHANGE_NAME_PROMPT");
      }
      
      public static function get CHAT_ALL() : String
      {
         return LangUtil.get("CHAT_ALL");
      }
      
      public static function get CHARACTOR_BREATH_TIP() : String
      {
         return LangUtil.get("CHARACTOR_BREATH_TIP");
      }
      
      public static function get WANG_BOSS_CELL_LEVEL() : String
      {
         return LangUtil.get("WANG_BOSS_CELL_LEVEL");
      }
      
      public static function get GUAJI_COLLECT_GOODS_LABELS_2() : String
      {
         return LangUtil.get("GUAJI_COLLECT_GOODS_LABELS_2");
      }
      
      public static function get QUEST_DIALOG_KEJIAO() : String
      {
         return LangUtil.get("QUEST_DIALOG_KEJIAO");
      }
      
      public static function get CHARACTOR_BTN_ADDFRIEND() : String
      {
         return LangUtil.get("CHARACTOR_BTN_ADDFRIEND");
      }
      
      public static function get PERSONAL_SHOP_60_PERCENTAGE() : String
      {
         return LangUtil.get("PERSONAL_SHOP_60_PERCENTAGE");
      }
      
      public static function get XIE_XIA() : String
      {
         return LangUtil.get("XIE_XIA");
      }
      
      public static function get POPUP_JIAZU() : String
      {
         return LangUtil.get("POPUP_JIAZU");
      }
      
      public static function get REQUIRE_QUSET() : String
      {
         return LangUtil.get("REQUIRE_QUSET");
      }
      
      public static function get EQUIPMENT_INC_MAGIC_DEFENCE() : String
      {
         return LangUtil.get("EQUIPMENT_INC_MAGIC_DEFENCE");
      }
      
      public static function get PRIZE_LOGIN_DESC() : String
      {
         return LangUtil.get("PRIZE_LOGIN_DESC");
      }
      
      public static function get EQUIP_STONE_CARRY_DESCS() : Array
      {
         return [EQUIP_STONE_CARRY_DESCS_1,EQUIP_STONE_CARRY_DESCS_2];
      }
      
      public static function get PETSKILLSELECTWINDOW_TITLE() : String
      {
         return LangUtil.get("PETSKILLSELECTWINDOW_TITLE");
      }
      
      public static function get WANG_BOSS_REFURBISH_TIMER() : String
      {
         return LangUtil.get("WANG_BOSS_REFURBISH_TIMER");
      }
      
      public static function get CURRENT_CENGSHU() : String
      {
         return LangUtil.get("CURRENT_CENGSHU");
      }
      
      public static function get SMALL_MAP_CHANNEL_BTN_TIP() : String
      {
         return LangUtil.get("SMALL_MAP_CHANNEL_BTN_TIP");
      }
      
      public static function get MENU_NAMES() : Array
      {
         return [KEYBOARD_SHORTCUT_KEY_CHAR,KEYBOARD_SHORTCUT_KEY_BAG,KEYBOARD_SHORTCUT_KEY_SKILL,KEYBOARD_SHORTCUT_KEY_PET,KEYBOARD_SHORTCUT_KEY_QUEST,KEYBOARD_SHORTCUT_KEY_TROOP,KEYBOARD_SHORTCUT_KEY_FRIEND,KEYBOARD_SHORTCUT_KEY_CONFRATERNITY,KEYBOARD_SHORTCUT_KEY_SHOP,KEYBOARD_SHORTCUT_KEY_KEYBOARD];
      }
      
      public static function get PROM_BAND_MONEY_GET() : String
      {
         return LangUtil.get("PROM_BAND_MONEY_GET");
      }
      
      public static function get FAMILLY_MANAGER_PIZHUN_RUZU() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_PIZHUN_RUZU");
      }
      
      public static function get TESHU_XIULI() : String
      {
         return LangUtil.get("TESHU_XIULI");
      }
      
      public static function get DATA_TITLE_1() : String
      {
         return LangUtil.get("DATA_TITLE_1");
      }
      
      public static function get DATA_TITLE_2() : String
      {
         return LangUtil.get("DATA_TITLE_2");
      }
      
      public static function get DATA_TITLE_3() : String
      {
         return LangUtil.get("DATA_TITLE_3");
      }
      
      public static function get DATA_TITLE_4() : String
      {
         return LangUtil.get("DATA_TITLE_4");
      }
      
      public static function get EQUIP_ITEM_CRASH_PROMPT() : String
      {
         return LangUtil.get("EQUIP_ITEM_CRASH_PROMPT");
      }
      
      public static function get DATA_TITLE_6() : String
      {
         return LangUtil.get("DATA_TITLE_6");
      }
      
      public static function get DATA_TITLE_7() : String
      {
         return LangUtil.get("DATA_TITLE_7");
      }
      
      public static function get DATA_TITLE_8() : String
      {
         return LangUtil.get("DATA_TITLE_8");
      }
      
      public static function get DATA_TITLE_9() : String
      {
         return LangUtil.get("DATA_TITLE_9");
      }
      
      public static function get DATA_TITLE_5() : String
      {
         return LangUtil.get("DATA_TITLE_5");
      }
      
      public static function get DESTROY_OK() : String
      {
         return LangUtil.get("DESTROY_OK");
      }
      
      public static function get TROOP_SAVE_MANIFESTO_BTN() : String
      {
         return LangUtil.get("TROOP_SAVE_MANIFESTO_BTN");
      }
      
      public static function get COPY_MIJUAN_JINRU() : String
      {
         return LangUtil.get("COPY_MIJUAN_JINRU");
      }
      
      public static function get ITEM_JOB_OK() : String
      {
         return LangUtil.get("ITEM_JOB_OK");
      }
      
      public static function get PETDATAMANAGER_NO_ENOUGH_TI_LI_PROMPT() : String
      {
         return LangUtil.get("PETDATAMANAGER_NO_ENOUGH_TI_LI_PROMPT");
      }
      
      public static function get CASH_SHOP_CASH_MONEY() : String
      {
         return LangUtil.get("CASH_SHOP_CASH_MONEY");
      }
      
      public static function get FAMILLY_LIST_WINDOW_ZHAOREN_YANZHENG() : String
      {
         return LangUtil.get("FAMILLY_LIST_WINDOW_ZHAOREN_YANZHENG");
      }
      
      public static function get HP_DRUG() : String
      {
         return LangUtil.get("HP_DRUG");
      }
      
      public static function get ITMEWINDOW_YUANBAO() : String
      {
         return LangUtil.get("ITMEWINDOW_YUANBAO");
      }
      
      public static function get PROM_WLKS() : String
      {
         return LangUtil.get("PROM_WLKS");
      }
      
      public static function get EQUIPMENT_EQUIP_S1() : String
      {
         return LangUtil.get("EQUIPMENT_EQUIP_S1");
      }
      
      public static function get menuArr() : Array
      {
         return [[MENU_PEIDAI,MENU_YIDONG,MENU_CHAIFEN,MENU_XIAOHUI,MENU_FADAOLIAOTIANKUANG,MENU_BAOSHIXIANGQIAN,MENU_POSUIXIUFU,MENU_QIANGHUA,MENU_SHENGJIE,MENU_XIANGQIANGOUYU],[MENU_CHONGWUPEIDAI,MENU_YIDONG,MENU_CHAIFEN,MENU_XIAOHUI,MENU_FADAOLIAOTIANKUANG,MENU_BAOSHIXIANGQIAN,MENU_QIANGHUA],[MENU_SHIYONG,MENU_USEALL,MENU_YIDONG,MENU_CHAIFEN,MENU_XIAOHUI,MENU_FADAOLIAOTIANKUANG],[MENU_SHIYONG,MENU_USEALL,MENU_YIDONG,MENU_CHAIFEN,MENU_XIAOHUI,MENU_FADAOLIAOTIANKUANG],[MENU_SHIYONG,MENU_USEALL,MENU_YIDONG,MENU_CHAIFEN,MENU_XIAOHUI,MENU_FADAOLIAOTIANKUANG],[MENU_SHIYONG,MENU_USEALL,MENU_YIDONG,MENU_CHAIFEN,MENU_XIAOHUI,MENU_FADAOLIAOTIANKUANG],[MENU_SHIYONG,MENU_USEALL,MENU_YIDONG,MENU_CHAIFEN,MENU_XIAOHUI,MENU_FADAOLIAOTIANKUANG],[MENU_YIDONG,MENU_CHAIFEN,MENU_XIAOHUI,MENU_FADAOLIAOTIANKUANG,MENU_HECHENG,MENU_BANGDING],[MENU_YIDONG,MENU_CHAIFEN,MENU_XIAOHUI,MENU_FADAOLIAOTIANKUANG,MENU_HECHENG,MENU_BANGDING],[MENU_YIDONG,MENU_CHAIFEN,MENU_XIAOHUI,MENU_FADAOLIAOTIANKUANG],[MENU_SHIYONG,MENU_USEALL
         ,MENU_YIDONG,MENU_CHAIFEN,MENU_XIAOHUI,MENU_FADAOLIAOTIANKUANG,MENU_BANGDING],[MENU_SHIYONG,MENU_USEALL,MENU_YIDONG,MENU_CHAIFEN,MENU_XIAOHUI,MENU_FADAOLIAOTIANKUANG],[MENU_YIDONG,MENU_CHAIFEN,MENU_XIAOHUI,MENU_FADAOLIAOTIANKUANG,MENU_CHONGZHI,MENU_HECHENG,MENU_BANGDING],[MENU_SHIYONG,MENU_USEALL,MENU_YIDONG,MENU_CHAIFEN,MENU_XIAOHUI,MENU_FADAOLIAOTIANKUANG],[MENU_SHIYONG,MENU_USEALL,MENU_YIDONG,MENU_CHAIFEN,MENU_XIAOHUI,MENU_FADAOLIAOTIANKUANG],[MENU_YIDONG,MENU_CHAIFEN,MENU_XIAOHUI,MENU_FADAOLIAOTIANKUANG],[""],[""],[MENU_YIDONG,MENU_CHAIFEN,MENU_XIAOHUI,MENU_FADAOLIAOTIANKUANG,MENU_BANGDING],[MENU_PEIDAI,MENU_YIDONG,MENU_CHAIFEN,MENU_XIAOHUI,MENU_FADAOLIAOTIANKUANG,MENU_KAIGUANG,MENU_LINGHUA,MENU_XILIAN]];
      }
      
      public static function get YU_LIAN_JIN_JIE_WINDOW_TITLE() : String
      {
         return LangUtil.get("YU_LIAN_JIN_JIE_WINDOW_TITLE");
      }
      
      public static function get RANK_PET_NAME() : String
      {
         return LangUtil.get("RANK_PET_NAME");
      }
      
      public static function get DATA_BTNTEXT_1() : String
      {
         return LangUtil.get("DATA_BTNTEXT_1");
      }
      
      public static function get DATA_BTNTEXT_2() : String
      {
         return LangUtil.get("DATA_BTNTEXT_2");
      }
      
      public static function get SHOP_CONFIRM_PRICE_BUY_MORE_TIP() : String
      {
         return LangUtil.get("SHOP_CONFIRM_PRICE_BUY_MORE_TIP");
      }
      
      public static function get DATA_BTNTEXT_4() : String
      {
         return LangUtil.get("DATA_BTNTEXT_4");
      }
      
      public static function get DATA_BTNTEXT_5() : String
      {
         return LangUtil.get("DATA_BTNTEXT_5");
      }
      
      public static function get GUILD_REGALIA() : String
      {
         return LangUtil.get("GUILD_REGALIA");
      }
      
      public static function get DATA_BTNTEXT_7() : String
      {
         return LangUtil.get("DATA_BTNTEXT_7");
      }
      
      public static function get TROOP_TAB_BTN_NEAR_TROOPS() : String
      {
         return LangUtil.get("TROOP_TAB_BTN_NEAR_TROOPS");
      }
      
      public static function get DATA_BTNTEXT_9() : String
      {
         return LangUtil.get("DATA_BTNTEXT_9");
      }
      
      public static function get ITEM_TIP_DROP_COUNT() : String
      {
         return LangUtil.get("ITEM_TIP_DROP_COUNT");
      }
      
      public static function get JINGMAI_PANE1_TUPO_PINGJING() : String
      {
         return LangUtil.get("JINGMAI_PANE1_TUPO_PINGJING");
      }
      
      public static function get DATA_BTNTEXT_6() : String
      {
         return LangUtil.get("DATA_BTNTEXT_6");
      }
      
      public static function get PETLAYERTAB_JIN_JIE_FAIL_PROMPT_2() : String
      {
         return LangUtil.get("PETLAYERTAB_JIN_JIE_FAIL_PROMPT_2");
      }
      
      public static function get DATA_BTNTEXT_8() : String
      {
         return LangUtil.get("DATA_BTNTEXT_8");
      }
      
      public static function get SHOULIJIAN_PANEL_HUODE_FANGSHI() : String
      {
         return LangUtil.get("SHOULIJIAN_PANEL_HUODE_FANGSHI");
      }
      
      public static function get DATA_BTNTEXT_3() : String
      {
         return LangUtil.get("DATA_BTNTEXT_3");
      }
      
      public static function get PETLAYERTAB_JIN_JIE_FAIL_PROMPT_1() : String
      {
         return LangUtil.get("PETLAYERTAB_JIN_JIE_FAIL_PROMPT_1");
      }
      
      public static function get STORAGE_DEPOSIT() : String
      {
         return LangUtil.get("STORAGE_DEPOSIT");
      }
      
      public static function get ITEM_INFO_WINDOW_INSERTED() : String
      {
         return LangUtil.get("ITEM_INFO_WINDOW_INSERTED");
      }
      
      public static function get SHOULIJIAN_PANEL_TESHU_SAY() : String
      {
         return LangUtil.get("SHOULIJIAN_PANEL_TESHU_SAY");
      }
      
      public static function get EQUIPMENT_EQUIP_SZ() : String
      {
         return LangUtil.get("EQUIPMENT_EQUIP_SZ");
      }
      
      public static function get TRADE_DESCRIPTION_AREA() : String
      {
         return LangUtil.get("TRADE_DESCRIPTION_AREA");
      }
      
      public static function get TRADE_LOCKED_ITEM() : String
      {
         return LangUtil.get("TRADE_LOCKED_ITEM");
      }
      
      public static function get DIANJUAN_BALANCE() : String
      {
         return LangUtil.get("DIANJUAN_BALANCE");
      }
      
      public static function get REMITMAP_IS_VIP() : String
      {
         return LangUtil.get("REMITMAP_IS_VIP");
      }
      
      public static function get GUAJI_PROMPT() : String
      {
         return LangUtil.get("GUAJI_PROMPT");
      }
      
      public static function get CHAT_BTN_SEND() : String
      {
         return LangUtil.get("CHAT_BTN_SEND");
      }
      
      public static function get SHOULIJIAN_PANEL_GAIN() : String
      {
         return LangUtil.get("SHOULIJIAN_PANEL_GAIN");
      }
      
      public static function get PETWINDOW_COMMON_TIP() : String
      {
         return LangUtil.get("PETWINDOW_COMMON_TIP");
      }
      
      public static function get MTOOTIP_LEVEL() : String
      {
         return LangUtil.get("MTOOTIP_LEVEL");
      }
      
      public static function get MTOOTIP_NOT_CANTRADE() : String
      {
         return LangUtil.get("MTOOTIP_NOT_CANTRADE");
      }
      
      public static function get XIN_FA() : String
      {
         return LangUtil.get("XIN_FA");
      }
      
      public static function get START_BTN() : String
      {
         return LangUtil.get("START_BTN");
      }
      
      public static function get SELCET_PLAYER_WINDOW_TITLE() : String
      {
         return LangUtil.get("SELCET_PLAYER_WINDOW_TITLE");
      }
      
      public static function get EQUIPMENT_ASSORT() : String
      {
         return LangUtil.get("EQUIPMENT_ASSORT");
      }
      
      public static function get CHAR_SECOND_ATTR_AVOID_TIP() : String
      {
         return LangUtil.get("CHAR_SECOND_ATTR_AVOID_TIP");
      }
      
      public static function get ITEM_ATTR_NAME_BSK() : String
      {
         return LangUtil.get("ITEM_ATTR_NAME_BSK");
      }
      
      public static function get SHOP_BAND_ITEM_CAN_NOT_SALE_TIP() : String
      {
         return LangUtil.get("SHOP_BAND_ITEM_CAN_NOT_SALE_TIP");
      }
      
      public static function get SKILL_TYPES() : Array
      {
         return [SKILL_TYPES_1,SKILL_TYPES_2];
      }
      
      public static function get SMALL_MAP_MAP_BTN_NAME() : String
      {
         return LangUtil.get("SMALL_MAP_MAP_BTN_NAME");
      }
      
      public static function get RANK_MY_RANK_NOT_ENOUGH() : String
      {
         return LangUtil.get("RANK_MY_RANK_NOT_ENOUGH");
      }
      
      public static function get TROOP_NEAR_MEMBER_COUNT_LABEL() : String
      {
         return LangUtil.get("TROOP_NEAR_MEMBER_COUNT_LABEL");
      }
      
      public static function get ACTIVITY_OPEN_TEXT() : String
      {
         return LangUtil.get("ACTIVITY_OPEN_TEXT");
      }
      
      public static function get GUAJI_PROFESSION_COMBOX_STRS_1() : String
      {
         return LangUtil.get("GUAJI_PROFESSION_COMBOX_STRS_1");
      }
      
      public static function get COPY_MCHECK() : String
      {
         return LangUtil.get("COPY_MCHECK");
      }
      
      public static function get QUEST_TRACKER_ITME_RENDERER_ZHIXIAN() : String
      {
         return LangUtil.get("QUEST_TRACKER_ITME_RENDERER_ZHIXIAN");
      }
      
      public static function get QUEST_ITEM_HAND_PET_TIP() : String
      {
         return LangUtil.get("QUEST_ITEM_HAND_PET_TIP");
      }
      
      public static function get CHARACTOR_ATKS() : String
      {
         return LangUtil.get("CHARACTOR_ATKS");
      }
      
      public static function get TROOP_CHANGE_CAPTAIN_TIP() : String
      {
         return LangUtil.get("TROOP_CHANGE_CAPTAIN_TIP");
      }
      
      public static function get CHARACTOR_BTN_PRAISE() : String
      {
         return LangUtil.get("CHARACTOR_BTN_PRAISE");
      }
      
      public static function get CHAR_SECOND_ATTR_STRONG() : String
      {
         return LangUtil.get("CHAR_SECOND_ATTR_STRONG");
      }
      
      public static function get TROOP_NEAR_MEMBER_NAME() : String
      {
         return LangUtil.get("TROOP_NEAR_MEMBER_NAME");
      }
      
      public static function get COMMON_MUTUAL() : String
      {
         return LangUtil.get("COMMON_MUTUAL");
      }
      
      public static function get KEYBOARD_OPERATE_BTNS() : Array
      {
         return [KEYBOARD_OPERATE_BTNS_1,KEYBOARD_OPERATE_BTNS_2,KEYBOARD_OPERATE_BTNS_3,KEYBOARD_OPERATE_BTNS_4];
      }
      
      public static function get FAMILLY_MANAGER_KAICHU() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_KAICHU");
      }
      
      public static function get ENCOURAGEX_QUSET() : String
      {
         return LangUtil.get("ENCOURAGEX_QUSET");
      }
      
      public static function get SHOP_BUY_MORE_TIP() : String
      {
         return LangUtil.get("SHOP_BUY_MORE_TIP");
      }
      
      public static function get SHOU_LI_JIAN_TISHENG_WINDOW_SHULIAN_DU() : String
      {
         return LangUtil.get("SHOU_LI_JIAN_TISHENG_WINDOW_SHULIAN_DU");
      }
      
      public static function get SHOP_MEND() : String
      {
         return LangUtil.get("MEND");
      }
      
      public static function get HAI_YUAN_LOAGING_NAME() : String
      {
         return LangUtil.get("HAI_YUAN_LOAGING_NAME");
      }
      
      public static function get EQUIP_UPGRADE_CAILIAO_DESCS_1() : String
      {
         return LangUtil.get("EQUIP_UPGRADE_CAILIAO_DESCS_1");
      }
      
      public static function get EQUIP_UPGRADE_CAILIAO_DESCS_2() : String
      {
         return LangUtil.get("EQUIP_UPGRADE_CAILIAO_DESCS_2");
      }
      
      public static function get EQUIPMENT_INCMDD() : String
      {
         return LangUtil.get("EQUIPMENT_INCMDD");
      }
      
      public static function get FAMILLY_MANAGER_ZUYUAN() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_ZUYUAN");
      }
      
      public static function get ENLARGE_GET_PASS() : String
      {
         return LangUtil.get("ENLARGE_GET_PASS");
      }
      
      public static function get ZUGONGLING_WINDOW_SAY() : String
      {
         return LangUtil.get("ZUGONGLING_WINDOW_SAY");
      }
      
      public static function get TROOP_NEAR_TROOP_LIST_LABEL() : String
      {
         return LangUtil.get("TROOP_NEAR_TROOP_LIST_LABEL");
      }
      
      public static function get SKILL_TOOLTIP_CD() : String
      {
         return LangUtil.get("SKILL_TOOLTIP_CD");
      }
      
      public static function get FEED_BACK_ERROR_TIP() : String
      {
         return LangUtil.get("FEED_BACK_ERROR_TIP");
      }
      
      public static function get PRIZE_ONLINE_LIST_STR() : String
      {
         return LangUtil.get("PRIZE_ONLINE_LIST_STR");
      }
      
      public static function get PERSONAL_SHOP_ITEM_COUNT_IS_SELL_UNIT_BEISHU() : String
      {
         return LangUtil.get("PERSONAL_SHOP_ITEM_COUNT_IS_SELL_UNIT_BEISHU");
      }
      
      public static function get FAMILLY_MANAGER_YAOQING_NI_JIARU() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_YAOQING_NI_JIARU");
      }
      
      public static function get YU_LIAN_DROP_BUTTON_NAMES() : Array
      {
         return [YU_LIAN_DROP_BUTTON_NAMES_1,YU_LIAN_DROP_BUTTON_NAMES_2,YU_LIAN_DROP_BUTTON_NAMES_3,YU_LIAN_DROP_BUTTON_NAMES_4];
      }
      
      public static function get DETAILS_SHUANG_XIU() : String
      {
         return LangUtil.get("DETAILS_SHUANG_XIU");
      }
      
      public static function get CHARACTOR_FAMILY_TIP() : String
      {
         return LangUtil.get("CHARACTOR_FAMILY_TIP");
      }
      
      public static function get COPY_FINISH_WINDOW_MINUTE() : String
      {
         return LangUtil.get("COPY_FINISH_WINDOW_MINUTE");
      }
      
      public static function get GUAJI_CHONGQU_AUTO_USE_EP_LABEL() : String
      {
         return LangUtil.get("GUAJI_CHONGQU_AUTO_USE_EP_LABEL");
      }
      
      public static function get TROOP_HP_BAR_TIP() : String
      {
         return LangUtil.get("TROOP_HP_BAR_TIP");
      }
      
      public static function get QUEST_DIALOG_ZHOUHUAN() : String
      {
         return LangUtil.get("QUEST_DIALOG_ZHOUHUAN");
      }
      
      public static function get GUWAN_SHOUJI_WINDOW_TITLE() : String
      {
         return LangUtil.get("GUWAN_SHOUJI_WINDOW_TITLE");
      }
      
      public static function get KEYBOARD_SHORTCUT_KEY_MUSIC_SWITCH() : String
      {
         return LangUtil.get("KEYBOARD_SHORTCUT_KEY_MUSIC_SWITCH");
      }
      
      public static function get FAMILLY_GONGXIAN_WINDOW_DONGSHU() : String
      {
         return LangUtil.get("FAMILLY_GONGXIAN_WINDOW_DONGSHU");
      }
      
      public static function get JINGMAI_PANE1_POINT_NAME() : String
      {
         return LangUtil.get("JINGMAI_PANE1_POINT_NAME");
      }
      
      public static function get SKILL_TOOLTIP_NOT_STUDY() : String
      {
         return LangUtil.get("SKILL_TOOLTIP_NOT_STUDY");
      }
      
      public static function get SHANG_WEI_KE_ZHI() : String
      {
         return LangUtil.get("SHANG_WEI_KE_ZHI");
      }
      
      public static function get REMITCOPY_JIAZU() : String
      {
         return LangUtil.get("REMITCOPY_JIAZU");
      }
      
      public static function get RANK_LIST_NAME() : String
      {
         return LangUtil.get("RANK_LIST_NAME");
      }
      
      public static function get CHAR_FIRST_ATTR_ATTACK_TIP() : String
      {
         return LangUtil.get("CHAR_FIRST_ATTR_ATTACK_TIP");
      }
      
      public static function get PET_FUSHEN_NAME() : String
      {
         return LangUtil.get("PET_FUSHEN_NAME");
      }
      
      public static function get PROM_HP_GET() : String
      {
         return LangUtil.get("PROM_HP_GET");
      }
      
      public static function get STORAGE_INPUT_GET_COIN_SUM() : String
      {
         return LangUtil.get("STORAGE_INPUT_GET_COIN_SUM");
      }
      
      public static function get PERSONAL_SHOP_MAXINT_SUBALTERN_NUMBER() : String
      {
         return LangUtil.get("PERSONAL_SHOP_MAXINT_SUBALTERN_NUMBER");
      }
      
      public static function get LOGIN_LET_SELECT_ACCOUNT() : String
      {
         return LangUtil.get("LOGIN_LET_SELECT_ACCOUNT");
      }
      
      public static function get SKILL_TOOLTIP_REQ_CHAR_LEVEL() : String
      {
         return LangUtil.get("SKILL_TOOLTIP_REQ_CHAR_LEVEL");
      }
      
      public static function get AWARD_BTN() : String
      {
         return LangUtil.get("AWARD_BTN");
      }
      
      public static function get SHOP_CLOSE_BTN() : String
      {
         return LangUtil.get("SHOP_CLOSE_BTN");
      }
      
      public static function get FAMILLY_MANAGER_KEYI_SHIYONG_NAME() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_KEYI_SHIYONG_NAME");
      }
      
      public static function get TESHU_XIULI_BTN() : String
      {
         return LangUtil.get("TESHU_XIULI_BTN");
      }
      
      public static function get PRIZE_LOGIN_DATE() : String
      {
         return LangUtil.get("PRIZE_LOGIN_DATE");
      }
      
      public static function get TROOP_MEMBER_MAX() : String
      {
         return LangUtil.get("TROOP_MEMBER_MAX");
      }
      
      public static function get MEND() : String
      {
         return LangUtil.get("MEND");
      }
      
      public static function get FAMILLY_MANAGER_CHANRANG_ZUYUAN() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_CHANRANG_ZUYUAN");
      }
      
      public static function get STALL_WINDOW_SALE_ITEM() : String
      {
         return LangUtil.get("STALL_WINDOW_SALE_ITEM");
      }
      
      public static function get IS_STONE_LEVEL_MAX() : String
      {
         return LangUtil.get("IS_STONE_LEVEL_MAX");
      }
      
      public static function get SHOULIJIAN_PANEL_CURRENT_XIULIAN_JINDU() : String
      {
         return LangUtil.get("SHOULIJIAN_PANEL_CURRENT_XIULIAN_JINDU");
      }
      
      public static function get LABA_COUNT() : String
      {
         return LangUtil.get("LABA_COUNT");
      }
      
      public static function get SPLIT_INPUT_QUANTITY() : String
      {
         return LangUtil.get("SPLIT_INPUT_QUANTITY");
      }
      
      public static function get EQUIPMENT_ACCESSORY() : String
      {
         return LangUtil.get("EQUIPMENT_ACCESSORY");
      }
      
      public static function get EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES() : Array
      {
         return [EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES_1,EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES_2,EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES_3,EQUIP_STRENGTH_DROP_ITEM_BTN_NAMES_4];
      }
      
      public static function get FAMILLY__WINDOW_TITLE() : String
      {
         return LangUtil.get("FAMILLY__WINDOW_TITLE");
      }
      
      public static function get PETWINDOW_GONGJIQIANLI_TIP() : String
      {
         return LangUtil.get("PETWINDOW_GONGJIQIANLI_TIP");
      }
      
      public static function get TROOP_KICK_TIP() : String
      {
         return LangUtil.get("TROOP_KICK_TIP");
      }
      
      public static function get SUCCESS_WINDOW_ZIDONG_KAISHI() : String
      {
         return LangUtil.get("SUCCESS_WINDOW_ZIDONG_KAISHI");
      }
      
      public static function get FRIEND_SHANCHU_LIANXIREN() : String
      {
         return LangUtil.get("FRIEND_SHANCHU_LIANXIREN");
      }
      
      public static function get NOT_SALE_ON_EQP_STONE() : String
      {
         return LangUtil.get("NOT_SALE_ON_EQP_STONE");
      }
      
      public static function get BUYEQP_WINDOW_BUY_COUNT() : String
      {
         return LangUtil.get("BUYEQP_WINDOW_BUY_COUNT");
      }
      
      public static function get DIALOG_BTN_NO() : String
      {
         return LangUtil.get("DIALOG_BTN_NO");
      }
      
      public static function get CLICK_TOO_FAST() : String
      {
         return LangUtil.get("CLICK_TOO_FAST");
      }
      
      public static function get EQUIPMENT_SERIES_TIP_ACTIVE() : String
      {
         return LangUtil.get("EQUIPMENT_SERIES_TIP_ACTIVE");
      }
      
      public static function get USER_INFO_BTN_TRADE_INVITE() : String
      {
         return LangUtil.get("USER_INFO_BTN_TRADE_INVITE");
      }
      
      public static function get DETAILS_TIMES_VIO() : String
      {
         return LangUtil.get("DETAILS_TIMES_VIO");
      }
      
      public static function get PETSTRONGTAB_NOT_STUDY_PET_SKILL() : String
      {
         return LangUtil.get("PETSTRONGTAB_NOT_STUDY_PET_SKILL");
      }
      
      public static function get EQUIPMENT_INCMHP() : String
      {
         return LangUtil.get("EQUIPMENT_INCMHP");
      }
      
      public static function get LASS_THAN_USERNAME() : String
      {
         return LangUtil.get("LASS_THAN_USERNAME");
      }
      
      public static function get MTOOTIP_USE_CASHSHOP() : String
      {
         return LangUtil.get("MTOOTIP_USE_CASHSHOP");
      }
      
      public static function get PERSONAL_SHOP_100W_HEREINBEFORE_COIN() : String
      {
         return LangUtil.get("PERSONAL_SHOP_100W_HEREINBEFORE_COIN");
      }
      
      public static function get LOGIN_ACCOUNT_NOT_EXISTS() : String
      {
         return LangUtil.get("LOGIN_ACCOUNT_NOT_EXISTS");
      }
      
      public static function get FAMILLY_MANAGER_BUNENG_QUEREN_KAICHU() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_BUNENG_QUEREN_KAICHU");
      }
      
      public static function get DIALOG_BTN_OK() : String
      {
         return LangUtil.get("DIALOG_BTN_OK");
      }
      
      public static function get PETWINDOW_XIE_DAI_SHU_LIANG() : String
      {
         return LangUtil.get("PETWINDOW_XIE_DAI_SHU_LIANG");
      }
      
      public static function get DEFFOR_DESINATION_SHOW_HAVING() : String
      {
         return LangUtil.get("DEFFOR_DESINATION_SHOW_HAVING");
      }
      
      public static function get MENU_USEALL() : String
      {
         return LangUtil.get("MENU_USEALL");
      }
      
      public static function get SHOW_ALL_FRIEND() : String
      {
         return LangUtil.get("SHOW_ALL_FRIEND");
      }
      
      public static function get RANK_PRAISE_COUNT() : String
      {
         return LangUtil.get("RANK_PRAISE_COUNT");
      }
      
      public static function get EQUIP_STRENGTH_DESC_TEMPLATE_4_1() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_DESC_TEMPLATE_4_1");
      }
      
      public static function get EQUIP_STRENGTH_DESC_TEMPLATE_4_2() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_DESC_TEMPLATE_4_2");
      }
      
      public static function get EQUIP_STRENGTH_DESC_TEMPLATE_4_3() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_DESC_TEMPLATE_4_3");
      }
      
      public static function get EQUIP_UPGRADE_DESCS_2() : String
      {
         return LangUtil.get("EQUIP_UPGRADE_DESCS_2");
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_1() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_1");
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_2() : Array
      {
         return [EQUIP_STRENGTH_FAIL_PROMPT_2_1,EQUIP_STRENGTH_FAIL_PROMPT_2_2,EQUIP_STRENGTH_FAIL_PROMPT_2_3];
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_3() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_3");
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_4() : Array
      {
         return [EQUIP_STRENGTH_FAIL_PROMPT_4_1,EQUIP_STRENGTH_FAIL_PROMPT_4_2,EQUIP_STRENGTH_FAIL_PROMPT_4_3,EQUIP_STRENGTH_FAIL_PROMPT_4_4,EQUIP_STRENGTH_FAIL_PROMPT_4_5,EQUIP_STRENGTH_FAIL_PROMPT_4_6];
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_5() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_5");
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_6() : Array
      {
         return [EQUIP_STRENGTH_FAIL_PROMPT_6_1,EQUIP_STRENGTH_FAIL_PROMPT_6_2,EQUIP_STRENGTH_FAIL_PROMPT_6_3,EQUIP_STRENGTH_FAIL_PROMPT_6_4,EQUIP_STRENGTH_FAIL_PROMPT_6_5,EQUIP_STRENGTH_FAIL_PROMPT_6_6];
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_7() : Array
      {
         return [EQUIP_STRENGTH_FAIL_PROMPT_7_1,EQUIP_STRENGTH_FAIL_PROMPT_7_2,EQUIP_STRENGTH_FAIL_PROMPT_7_3];
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_8() : Array
      {
         return [EQUIP_STRENGTH_FAIL_PROMPT_8_1,EQUIP_STRENGTH_FAIL_PROMPT_8_2,EQUIP_STRENGTH_FAIL_PROMPT_8_3];
      }
      
      public static function get EXP_INFO() : String
      {
         return LangUtil.get("EXP_INFO");
      }
      
      public static function get ITEM_HM() : String
      {
         return LangUtil.get("ITEM_HM");
      }
      
      public static function get PETWINDOW_XUNYANG_BTN_NAME() : String
      {
         return LangUtil.get("PETWINDOW_XUNYANG_BTN_NAME");
      }
      
      public static function get WASH_POINT_BTN_CANCEL() : String
      {
         return LangUtil.get("WASH_POINT_BTN_CANCEL");
      }
      
      public static function get ITEM_HP() : String
      {
         return LangUtil.get("ITEM_HP");
      }
      
      public static function get EQUIP_STRENGTH_FAIL_PROMPT_9() : String
      {
         return LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_9");
      }
      
      public static function get POPUP_FRIEND() : String
      {
         return LangUtil.get("POPUP_FRIEND");
      }
      
      public static function get COLOR_MID_ERR() : String
      {
         return LangUtil.get("COLOR_MID_ERR");
      }
      
      public static function get EQUIP_UPGRADE_DESCS_1() : String
      {
         return LangUtil.get("EQUIP_UPGRADE_DESCS_1");
      }
      
      public static function get KEYBOARD_SHORTCUT_KEY_ESC() : String
      {
         return LangUtil.get("KEYBOARD_SHORTCUT_KEY_ESC");
      }
      
      public static function get CLEAR_UP_CD_WINDOW_TISHI() : String
      {
         return LangUtil.get("CLEAR_UP_CD_WINDOW_TISHI");
      }
      
      public static function get GUAJI_QULITY_COMBOX_STRS_1() : String
      {
         return LangUtil.get("GUAJI_QULITY_COMBOX_STRS_1");
      }
      
      public static function get GUAJI_QULITY_COMBOX_STRS_2() : String
      {
         return LangUtil.get("GUAJI_QULITY_COMBOX_STRS_2");
      }
      
      public static function get GUAJI_QULITY_COMBOX_STRS_3() : String
      {
         return LangUtil.get("GUAJI_QULITY_COMBOX_STRS_3");
      }
      
      public static function get GUAJI_QULITY_COMBOX_STRS_4() : String
      {
         return LangUtil.get("GUAJI_QULITY_COMBOX_STRS_4");
      }
      
      public static function get GUAJI_QULITY_COMBOX_STRS_5() : String
      {
         return LangUtil.get("GUAJI_QULITY_COMBOX_STRS_5");
      }
      
      public static function get UNION_QUITE_CHAT_TIP_REFUSE_INVITE() : String
      {
         return LangUtil.get("UNION_QUITE_CHAT_TIP_REFUSE_INVITE");
      }
      
      public static function get GUIDETIPPANE_UPGRADE() : String
      {
         return LangUtil.get("GUIDETIPPANE_UPGRADE");
      }
      
      public static function get FAMILLY_MANAGER_TUICHU_JIAZU_SUCCESS() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_TUICHU_JIAZU_SUCCESS");
      }
      
      public static function get FAMILLY_MANAGER_RENMING_ZUYUAN() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_RENMING_ZUYUAN");
      }
      
      public static function get QUEST_BTN_ACCEPT_QUEST() : String
      {
         return LangUtil.get("QUEST_BTN_ACCEPT_QUEST");
      }
      
      public static function get EQUIPMENT_LONGCOAT() : String
      {
         return LangUtil.get("EQUIPMENT_LONGCOAT");
      }
      
      public static function get THROUGH_SHOULIJIAN_BENCI_XINGYUNZHI() : String
      {
         return LangUtil.get("THROUGH_SHOULIJIAN_BENCI_XINGYUNZHI");
      }
      
      public static function get EQUIPMENT_COAT() : String
      {
         return LangUtil.get("EQUIPMENT_COAT");
      }
      
      public static function get FAMILLY_UPGRADE_WINDOW_SHENGJI() : String
      {
         return LangUtil.get("FAMILLY_UPGRADE_WINDOW_SHENGJI");
      }
      
      public static function get RANK_MY_RANK() : String
      {
         return LangUtil.get("RANK_MY_RANK");
      }
      
      public static function get CLEAR_UP_CD_WINDOW_NEED_COIN() : String
      {
         return LangUtil.get("CLEAR_UP_CD_WINDOW_NEED_COIN");
      }
      
      public static function get REMITMAP_WINDOW_KUAISU() : String
      {
         return LangUtil.get("REMITMAP_WINDOW_KUAISU");
      }
      
      public static function get FAMILLY_CREATE_EMBLEM_TIP() : String
      {
         return LangUtil.get("FAMILLY_CREATE_EMBLEM_TIP");
      }
      
      public static function get FOUND_ROAD() : String
      {
         return LangUtil.get("FOUND_ROAD");
      }
      
      public static function get KEYBOARD_SHORTCUT_KEY_FRIEND() : String
      {
         return LangUtil.get("KEYBOARD_SHORTCUT_KEY_FRIEND");
      }
      
      public static function get TIME_DATE() : String
      {
         return LangUtil.get("TIME_DATE");
      }
      
      public static function get MAX_HP() : String
      {
         return LangUtil.get("MAX_HP");
      }
      
      public static function get PERSONAL_SHOP_ITEM_PRICE() : String
      {
         return LangUtil.get("PERSONAL_SHOP_ITEM_PRICE");
      }
      
      public static function get REMITMAP_WINDOW_OUTPUT() : String
      {
         return LangUtil.get("REMITMAP_WINDOW_OUTPUT");
      }
      
      public static function get SKILL_TOOLTIP_REQ_BREATH() : String
      {
         return LangUtil.get("SKILL_TOOLTIP_REQ_BREATH");
      }
      
      public static function get QUEST_ACTIVITY() : String
      {
         return LangUtil.get("QUEST_ACTIVITY");
      }
      
      public static function get EQUIP_UPGRADE_DESCS() : Array
      {
         return [EQUIP_UPGRADE_DESCS_1,EQUIP_UPGRADE_DESCS_2];
      }
      
      public static function get FAMILLY__WINDOW_CHATNAME() : String
      {
         return LangUtil.get("FAMILLY__WINDOW_CHATNAME");
      }
      
      public static function get CASH_SHOP_BAND_MONEY() : String
      {
         return LangUtil.get("CASH_SHOP_BAND_MONEY");
      }
      
      public static function get EQUIP_STRENGTH_STRENGTH_BTN_NAMES() : Array
      {
         return [EQUIP_STRENGTH_STRENGTH_BTN_NAMES_1,EQUIP_STRENGTH_STRENGTH_BTN_NAMES_2,EQUIP_STRENGTH_STRENGTH_BTN_NAMES_3,EQUIP_STRENGTH_STRENGTH_BTN_NAMES_4,EQUIP_STRENGTH_STRENGTH_BTN_NAMES_5];
      }
      
      public static function get REMITCOPY_JOB() : String
      {
         return LangUtil.get("REMITCOPY_JOB");
      }
      
      public static function get SYSTEM_CONFIG_FORBID_ADD_FRIEND() : String
      {
         return LangUtil.get("SYSTEM_CONFIG_FORBID_ADD_FRIEND");
      }
      
      public static function get AVEYOND() : String
      {
         return LangUtil.get("AVEYOND");
      }
      
      public static function get XIU_XING_BTN_TIP() : String
      {
         return LangUtil.get("XIU_XING_BTN_TIP");
      }
      
      public static function get HUIBAO_HORTATION() : String
      {
         return LangUtil.get("HUIBAO_HORTATION");
      }
      
      public static function get THROUGHALLMAI_WINDOW_MIDDLE() : String
      {
         return LangUtil.get("THROUGHALLMAI_WINDOW_MIDDLE");
      }
      
      public static function get KEYBOARD_TIP_CANCEL_ALL_RESET() : String
      {
         return LangUtil.get("KEYBOARD_TIP_CANCEL_ALL_RESET");
      }
      
      public static function get CUE_GRID_TYPE_NAMES_ZUDUI() : String
      {
         return LangUtil.get("CUE_GRID_TYPE_NAMES_ZUDUI");
      }
      
      public static function get JIZU_MODE() : String
      {
         return LangUtil.get("JIZU_MODE");
      }
      
      public static function get TROOP_NEAR_MEMBER_LIST_LABEL() : String
      {
         return LangUtil.get("TROOP_NEAR_MEMBER_LIST_LABEL");
      }
      
      public static function get SKILL_STUDY_BTN() : String
      {
         return LangUtil.get("SKILL_STUDY_BTN");
      }
      
      public static function get COPY_TONGGUAN_JIANGLI_TEXT() : String
      {
         return LangUtil.get("COPY_TONGGUAN_JIANGLI_TEXT");
      }
      
      public static function get FAMILLY_GONGXIAN_WINDOW_XIASHU() : String
      {
         return LangUtil.get("FAMILLY_GONGXIAN_WINDOW_XIASHU");
      }
      
      public static function get MTOOTIP_CANTRADE() : String
      {
         return LangUtil.get("MTOOTIP_CANTRADE");
      }
      
      public static function get REMITMAP_WINDOW_FUBEN_BUNENG_CHUANSONG() : String
      {
         return LangUtil.get("REMITMAP_WINDOW_FUBEN_BUNENG_CHUANSONG");
      }
      
      public static function get PRIZE_UPGRADE_DESC() : String
      {
         return LangUtil.get("PRIZE_UPGRADE_DESC");
      }
      
      public static function get EQUIPMENT_INCMMP() : String
      {
         return LangUtil.get("EQUIPMENT_INCMMP");
      }
      
      public static function get REMITMAP_WINDOW_BOSS_TIME() : String
      {
         return LangUtil.get("REMITMAP_WINDOW_BOSS_TIME");
      }
      
      public static function get TROOP_CHANGE_LEADER_BTN() : String
      {
         return LangUtil.get("TROOP_CHANGE_LEADER_BTN");
      }
      
      public static function get PEISKILLITEMRENDERER_TUIJIAN_ATTACK_PET_STUDY() : String
      {
         return LangUtil.get("PEISKILLITEMRENDERER_TUIJIAN_ATTACK_PET_STUDY");
      }
      
      public static function get FAMILLY_LIST_WINDOW_JIAHUI_LEVEL() : String
      {
         return LangUtil.get("FAMILLY_LIST_WINDOW_JIAHUI_LEVEL");
      }
      
      public static function get ITEM_COOL_WARNING() : String
      {
         return LangUtil.get("ITEM_COOL_WARNING");
      }
      
      public static function get SHOULIJIAN_PANEL_GONGJI_NENGLI() : String
      {
         return LangUtil.get("SHOULIJIAN_PANEL_GONGJI_NENGLI");
      }
      
      public static function get REPLACE_FLAG() : String
      {
         return LangUtil.get("REPLACE_FLAG");
      }
      
      public static function get CHARACTOR_TITLE() : String
      {
         return LangUtil.get("CHARACTOR_TITLE");
      }
      
      public static function get QUEST_BTN_FIND_NPC() : String
      {
         return LangUtil.get("QUEST_BTN_FIND_NPC");
      }
      
      public static function get CUE_GRID_TYPE_NAMES_ZUDUI_1() : String
      {
         return LangUtil.get("CUE_GRID_TYPE_NAMES_ZUDUI_1");
      }
      
      public static function get PRIZE_ONLINE_PANE2_BENZHOU_TIME() : String
      {
         return LangUtil.get("PRIZE_ONLINE_PANE2_BENZHOU_TIME");
      }
      
      public static function get FAMILLY_UPGRADE_WINDOW_SHENGJI_OK() : String
      {
         return LangUtil.get("FAMILLY_UPGRADE_WINDOW_SHENGJI_OK");
      }
      
      public static function get SYSTEM_CONFIG_FORBID_WHISPER() : String
      {
         return LangUtil.get("SYSTEM_CONFIG_FORBID_WHISPER");
      }
      
      public static function get FAMILLY_WINDOW_JIAZU_WEISHOU() : String
      {
         return LangUtil.get("FAMILLY_WINDOW_JIAZU_WEISHOU");
      }
      
      public static function get CUE_GRID_TYPE_NAMES_JIAOYI() : String
      {
         return LangUtil.get("CUE_GRID_TYPE_NAMES_JIAOYI");
      }
      
      public static function get FAMILLY_CREATE_NAME_TIP() : String
      {
         return LangUtil.get("FAMILLY_CREATE_NAME_TIP");
      }
      
      public static function get ITEM_MP() : String
      {
         return LangUtil.get("ITEM_MP");
      }
      
      public static function get CHAR_SECOND_ATTR_ATTACK_TIP() : String
      {
         return LangUtil.get("CHAR_SECOND_ATTR_ATTACK_TIP");
      }
      
      public static function get GIFT_CODE_BTN_TIP() : String
      {
         return LangUtil.get("GIFT_CODE_BTN_TIP");
      }
      
      public static function get STORAGE_TAKE_OUT_MORE_TIP() : String
      {
         return LangUtil.get("STORAGE_TAKE_OUT_MORE_TIP");
      }
      
      public static function get GUAJI_LEVEL_COMBOX_STRS_LABEL_2() : String
      {
         return LangUtil.get("GUAJI_LEVEL_COMBOX_STRS_LABEL_2");
      }
      
      public static function get GUAJI_LEVEL_COMBOX_STRS_LABEL_3() : String
      {
         return LangUtil.get("GUAJI_LEVEL_COMBOX_STRS_LABEL_3");
      }
      
      public static function get GUAJI_LEVEL_COMBOX_STRS_LABEL_4() : String
      {
         return LangUtil.get("GUAJI_LEVEL_COMBOX_STRS_LABEL_4");
      }
      
      public static function get GUAJI_LEVEL_COMBOX_STRS_LABEL_5() : String
      {
         return LangUtil.get("GUAJI_LEVEL_COMBOX_STRS_LABEL_5");
      }
      
      public static function get EQUIPMENT_SERIES_DATA_NAME_1() : String
      {
         return LangUtil.get("EQUIPMENT_SERIES_DATA_NAME_1");
      }
      
      public static function get EQUIPMENT_SERIES_DATA_NAME_2() : String
      {
         return LangUtil.get("EQUIPMENT_SERIES_DATA_NAME_2");
      }
      
      public static function get EQUIPMENT_SERIES_DATA_NAME_3() : String
      {
         return LangUtil.get("EQUIPMENT_SERIES_DATA_NAME_3");
      }
      
      public static function get EQUIPMENT_SERIES_DATA_NAME_4() : String
      {
         return LangUtil.get("EQUIPMENT_SERIES_DATA_NAME_4");
      }
      
      public static function get FAMILLY_MANAGER_NI_MEIYOU_TANHELING() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_NI_MEIYOU_TANHELING");
      }
      
      public static function get SYSTEM_CONFIG_SHORTCUT_KEY_SWITCH() : String
      {
         return LangUtil.get("SYSTEM_CONFIG_SHORTCUT_KEY_SWITCH");
      }
      
      public static function get GUAJI_LEVEL_COMBOX_STRS_LABEL_6() : String
      {
         return LangUtil.get("GUAJI_LEVEL_COMBOX_STRS_LABEL_6");
      }
      
      public static function get GUAJI_LEVEL_COMBOX_STRS_LABEL_7() : String
      {
         return LangUtil.get("GUAJI_LEVEL_COMBOX_STRS_LABEL_7");
      }
      
      public static function get GUAJI_LEVEL_COMBOX_STRS_LABEL_1() : String
      {
         return LangUtil.get("GUAJI_LEVEL_COMBOX_STRS_LABEL_1");
      }
      
      public static function get PETSKILLRESETWINDOW_RESET_SKILL_PROMPT_1() : String
      {
         return LangUtil.get("PETSKILLRESETWINDOW_RESET_SKILL_PROMPT_1");
      }
      
      public static function get PETSKILLRESETWINDOW_RESET_SKILL_PROMPT_2() : String
      {
         return LangUtil.get("PETSKILLRESETWINDOW_RESET_SKILL_PROMPT_2");
      }
      
      public static function get MTOOTIP_BASS_ARRT() : String
      {
         return LangUtil.get("MTOOTIP_BASS_ARRT");
      }
      
      public static function get ACTIVITY_TYPE() : String
      {
         return LangUtil.get("ACTIVITY_TYPE");
      }
      
      public static function get THROUGH_SHOULIJIAN_WINDOW_JINGHUA() : String
      {
         return LangUtil.get("THROUGH_SHOULIJIAN_WINDOW_JINGHUA");
      }
      
      public static function get PETSKILLRESETWINDOW_RESET_SKILL_PROMPT_3() : String
      {
         return LangUtil.get("PETSKILLRESETWINDOW_RESET_SKILL_PROMPT_3");
      }
      
      public static function get STORAGE_CLOSE_BTN() : String
      {
         return LangUtil.get("STORAGE_CLOSE_BTN");
      }
      
      public static function get PROM_LEVE_UP() : String
      {
         return LangUtil.get("PROM_LEVE_UP");
      }
      
      public static function get KEYBOARD_SHORTCUT_KEY_SHOP() : String
      {
         return LangUtil.get("KEYBOARD_SHORTCUT_KEY_SHOP");
      }
      
      public static function get PET_EQUIP_STRS() : Array
      {
         return [PET_EQUIP_STRS_1,PET_EQUIP_STRS_2,PET_EQUIP_STRS_3,PET_EQUIP_STRS_4,PET_EQUIP_STRS_5];
      }
      
      public static function get SHOULIJIAN_PANEL_XIULIAN_JINADU() : String
      {
         return LangUtil.get("SHOULIJIAN_PANEL_XIULIAN_JINADU");
      }
      
      public static function get DATA_TITLE_10() : String
      {
         return LangUtil.get("DATA_TITLE_10");
      }
      
      public static function get DATA_TITLE_11() : String
      {
         return LangUtil.get("DATA_TITLE_11");
      }
      
      public static function get DATA_TITLE_12() : String
      {
         return LangUtil.get("DATA_TITLE_12");
      }
      
      public static function get DATA_TITLE_13() : String
      {
         return LangUtil.get("DATA_TITLE_13");
      }
      
      public static function get DATA_TITLE_15() : String
      {
         return LangUtil.get("DATA_TITLE_15");
      }
      
      public static function get DATA_TITLE_16() : String
      {
         return LangUtil.get("DATA_TITLE_16");
      }
      
      public static function get DATA_TITLE_17() : String
      {
         return LangUtil.get("DATA_TITLE_17");
      }
      
      public static function get STALLDATA_MANAGER_SAY() : String
      {
         return LangUtil.get("STALLDATA_MANAGER_SAY");
      }
      
      public static function get MAX_MP() : String
      {
         return LangUtil.get("MAX_MP");
      }
      
      public static function get CHAR_TAB_BTN() : Array
      {
         return [CHAR_TAB_BTN_1,CHAR_TAB_BTN_2,CHAR_TAB_BTN_5,CHAR_TAB_BTN_3,CHAR_TAB_BTN_4];
      }
      
      public static function get CHARACTOR_NAME() : String
      {
         return LangUtil.get("CHARACTOR_NAME");
      }
      
      public static function get PETFAITHTAB_DESC_1() : String
      {
         return LangUtil.get("PETFAITHTAB_DESC_1");
      }
      
      public static function get ACCEDE_BTN() : String
      {
         return LangUtil.get("ACCEDE_BTN");
      }
      
      public static function get STALL_MODIFY_BUTTON_NAME() : String
      {
         return LangUtil.get("STALL_MODIFY_BUTTON_NAME");
      }
      
      public static function get SYSTEM_CONFIG_SHORTCUT_KEY() : String
      {
         return LangUtil.get("SYSTEM_CONFIG_SHORTCUT_KEY");
      }
      
      public static function get REMITCOPY_COPY_REWARD() : String
      {
         return LangUtil.get("REMITCOPY_COPY_REWARD");
      }
      
      public static function get FAMILLY_MEMBERS_ZHIWU() : String
      {
         return LangUtil.get("FAMILLY_MEMBERS_ZHIWU");
      }
      
      public static function get SHUANG_XIU_BTN_TIP() : String
      {
         return LangUtil.get("SHUANG_XIU_BTN_TIP");
      }
      
      public static function get PETFAITHTAB_DESC_3() : String
      {
         return LangUtil.get("PETFAITHTAB_DESC_3");
      }
      
      public static function get EQUIPMENT_SERIES_TIP_UNACTIVE() : String
      {
         return LangUtil.get("EQUIPMENT_SERIES_TIP_UNACTIVE");
      }
      
      public static function get KEYBOARD_SHORTCUT_KEY_RIGHT() : String
      {
         return LangUtil.get("KEYBOARD_SHORTCUT_KEY_RIGHT");
      }
      
      public static function get CASH_SHOP_SEARCH_NO_ITEMS() : String
      {
         return LangUtil.get("CASH_SHOP_SEARCH_NO_ITEMS");
      }
      
      public static function get FRIEND() : String
      {
         return LangUtil.get("FRIEND");
      }
      
      public static function get LOGIN_PASSWORD_WRONG() : String
      {
         return LangUtil.get("LOGIN_PASSWORD_WRONG");
      }
      
      public static function get PETFAITHTAB_DESC_2() : String
      {
         return LangUtil.get("PETFAITHTAB_DESC_2");
      }
      
      public static function get KEYBOARD_SHORTCUT_KEY_CHANGE_ATTACK_TARGET() : String
      {
         return LangUtil.get("KEYBOARD_SHORTCUT_KEY_CHANGE_ATTACK_TARGET");
      }
      
      public static function get PETWINDOW_TONGLINGSHOU_DESC() : String
      {
         return LangUtil.get("PETWINDOW_TONGLINGSHOU_DESC");
      }
      
      public static function get STONE_LOAGING_NAME() : String
      {
         return LangUtil.get("STONE_LOAGING_NAME");
      }
      
      public static function get CHENGMI_SYSTEM_MANAGER_TIME() : String
      {
         return LangUtil.get("CHENGMI_SYSTEM_MANAGER_TIME");
      }
      
      public static function get SKILLSTUDYCONDITION_XUYAO_XIELUNYAN() : Array
      {
         return ["",LangUtil.get("TONGSHU_WINDOW_DANGOUYU"),LangUtil.get("TONGSHU_WINDOW_SHUANGGOUYU"),LangUtil.get("TONGSHU_WINDOW_SANGOUYU"),LangUtil.get("TONGSHU_WINDOW_YUEDU"),LangUtil.get("TONGSHU_WINDOW_TIANZHAO"),LangUtil.get("TONGSHU_WINDOW_XUZUOZHINAN"),LangUtil.get("TONGSHU_WINDOW_YIXIENAZHI"),LangUtil.get("TONGSHU_WINDOW_YONGHENG"),"轮回眼","六勾玉轮回眼","轮回写轮眼","净眼"];
      }
      
      public static function get EQUIP_STONE_CARRY_DESCS_1() : String
      {
         return LangUtil.get("EQUIP_STONE_CARRY_DESCS_1");
      }
      
      public static function get EQUIP_STONE_CARRY_DESCS_2() : String
      {
         return LangUtil.get("EQUIP_STONE_CARRY_DESCS_2");
      }
      
      public static function get CHAR_GAIN_FAME() : String
      {
         return LangUtil.get("CHAR_GAIN_FAME");
      }
      
      public static function get PETSTRONGTAB_CURRENT_PET_SKILL() : String
      {
         return LangUtil.get("PETSTRONGTAB_CURRENT_PET_SKILL");
      }
      
      public static function get GUWAN_SHOUJI_REFER_KAPIAN_BTN_TIP() : String
      {
         return LangUtil.get("GUWAN_SHOUJI_REFER_KAPIAN_BTN_TIP");
      }
      
      public static function get CHENG_JIU_JINDU() : String
      {
         return LangUtil.get("CHENG_JIU_JINDU");
      }
      
      public static function get PETFAITHTAB_DESC_4() : String
      {
         return LangUtil.get("PETFAITHTAB_DESC_4");
      }
      
      public static function get DUIWU() : String
      {
         return LangUtil.get("DUIWU");
      }
      
      public static function get CHOURENTAB_SAY() : String
      {
         return LangUtil.get("CHOURENTAB_SAY");
      }
      
      public static function get FAMILLY_WINDOW_XIANREN_ZUZHANG() : String
      {
         return LangUtil.get("FAMILLY_WINDOW_XIANREN_ZUZHANG");
      }
      
      public static function get ITEM_SEALED_BOOK() : String
      {
         return LangUtil.get("ITEM_SEALED_BOOK");
      }
      
      public static function get PVPBTN_PEACE() : String
      {
         return LangUtil.get("PVPBTN_PEACE");
      }
      
      public static function get PRIZE_LAST_MONTH_TIME_TEXT() : String
      {
         return LangUtil.get("PRIZE_LAST_MONTH_TIME_TEXT");
      }
      
      public static function get BAILIAN_WINDOW_SAY() : String
      {
         return LangUtil.get("BAILIAN_WINDOW_SAY");
      }
      
      public static function get COPY_MEED() : String
      {
         return LangUtil.get("COPY_MEED");
      }
      
      public static function get PETWINDOW_PINGJI() : String
      {
         return LangUtil.get("PETWINDOW_PINGJI");
      }
      
      public static function get SELECT_TYPE_XINFA() : String
      {
         return LangUtil.get("SELECT_TYPE_XINFA");
      }
      
      public static function get KEYBOARD_SHORTCUT_KEY_ATK() : String
      {
         return LangUtil.get("KEYBOARD_SHORTCUT_KEY_ATK");
      }
      
      public static function get SKILL_TOOLTIP_REQ_COIN() : String
      {
         return LangUtil.get("SKILL_TOOLTIP_REQ_COIN");
      }
      
      public static function get CHONG_MAI_PROMPT_2() : String
      {
         return LangUtil.get("CHONG_MAI_PROMPT_2");
      }
      
      public static function get CHONG_MAI_PROMPT_3() : String
      {
         return LangUtil.get("CHONG_MAI_PROMPT_3");
      }
      
      public static function get TROOP_TIP_MORE_MEMBER_MORE_EXP() : String
      {
         return LangUtil.get("TROOP_TIP_MORE_MEMBER_MORE_EXP");
      }
      
      public static function get PETWINDOW_FANGYUQIANLI() : String
      {
         return LangUtil.get("PETWINDOW_FANGYUQIANLI");
      }
      
      public static function get STORAGE_CONFIRM_SAVE_TIP() : String
      {
         return LangUtil.get("STORAGE_CONFIRM_SAVE_TIP");
      }
      
      public static function get GUAJI_AUTO_WULIN_LABEL() : String
      {
         return LangUtil.get("GUAJI_AUTO_WULIN_LABEL");
      }
      
      public static function get SHUANG_XIU() : String
      {
         return LangUtil.get("SHUANG_XIU");
      }
      
      public static function get QUEST_BTN_HANDLE_QUEST() : String
      {
         return LangUtil.get("QUEST_BTN_HANDLE_QUEST");
      }
      
      public static function get ITEM_INFO_WINDOW_TITLE() : String
      {
         return LangUtil.get("ITEM_INFO_WINDOW_TITLE");
      }
      
      public static function get EQUIP_STONE_FAIL_PROMPT_2() : String
      {
         return LangUtil.get("EQUIP_STONE_FAIL_PROMPT_2");
      }
      
      public static function get TROOP_TITLE() : String
      {
         return LangUtil.get("TROOP_TITLE");
      }
      
      public static function get COPY_CELL_COUNT() : String
      {
         return LangUtil.get("COPY_CELL_COUNT");
      }
      
      public static function get EQUIP_STONE_FAIL_PROMPT_1() : String
      {
         return LangUtil.get("EQUIP_STONE_FAIL_PROMPT_1");
      }
      
      public static function get CHAT_TIP_PLAYER_OFF_ONLINE() : String
      {
         return LangUtil.get("CHAT_TIP_PLAYER_OFF_ONLINE");
      }
      
      public static function get FAMILLY_GONGXIAN_WINDOW_LEVEL() : String
      {
         return LangUtil.get("FAMILLY_GONGXIAN_WINDOW_LEVEL");
      }
      
      public static function get CHAR_OTHER_TAB_BTN() : Array
      {
         return [CHAR_OTHER_TAB_BTN_1,CHAR_OTHER_TAB_BTN_2,CHAR_OTHER_TAB_BTN_3];
      }
      
      public static function get FAMILLY_SKILL_WINDOW() : String
      {
         return LangUtil.get("FAMILLY_SKILL_WINDOW");
      }
      
      public static function get CHARACTOR_WLKS() : String
      {
         return LangUtil.get("CHARACTOR_WLKS");
      }
      
      public static function get RANK_LIST_RENJIE_BANG() : String
      {
         return LangUtil.get("RANK_LIST_RENJIE_BANG");
      }
      
      public static function get PACK_MONEY() : String
      {
         return LangUtil.get("PACK_MONEY");
      }
      
      public static function get SEARCHPLAYER_WINDOW_MENPAI() : String
      {
         return LangUtil.get("SEARCHPLAYER_WINDOW_MENPAI");
      }
      
      public static function get EQUIPMENT_INC_WEAPON_AVOID() : String
      {
         return LangUtil.get("EQUIPMENT_INC_WEAPON_AVOID");
      }
      
      public static function get SHOP_CONFIRM_SELL_TIP() : String
      {
         return LangUtil.get("SHOP_CONFIRM_SELL_TIP");
      }
      
      public static function get DEFFOR_DESINATION_WIN_COUNT() : String
      {
         return LangUtil.get("DEFFOR_DESINATION_WIN_COUNT");
      }
      
      public static function get FAMILLY_MANAGER_SORRY_ZHANYONG_NAME() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_SORRY_ZHANYONG_NAME");
      }
      
      public static function get CHONG_MAI_PROMPT_1() : String
      {
         return LangUtil.get("CHONG_MAI_PROMPT_1");
      }
      
      public static function get MTOOTIP_BUY_TOTAL_PRICE() : String
      {
         return LangUtil.get("MTOOTIP_BUY_TOTAL_PRICE");
      }
      
      public static function get NOTICE_PLAYER_INFO_WINDOW_SINGLETON() : String
      {
         return LangUtil.get("NOTICE_PLAYER_INFO_WINDOW_SINGLETON");
      }
      
      public static function get JINGMAI_SOURCE_LI_JING_MEN() : String
      {
         return LangUtil.get("JINGMAI_SOURCE_LI_JING_MEN");
      }
      
      public static function get PRIZE_VIEW_GIFT_DESC() : String
      {
         return LangUtil.get("PRIZE_VIEW_GIFT_DESC");
      }
      
      public static function get ITMEWINDOW_MONEY() : String
      {
         return LangUtil.get("ITMEWINDOW_MONEY");
      }
      
      public static function get JINGMAI_SOURCE_LI_SHANG_MEN() : String
      {
         return LangUtil.get("JINGMAI_SOURCE_LI_SHANG_MEN");
      }
      
      public static function get PERSONAL_SHOP_40_PERCENTAGE() : String
      {
         return LangUtil.get("PERSONAL_SHOP_40_PERCENTAGE");
      }
      
      public static function get FAMILLY_FLAG_MAX_COUNT() : String
      {
         return LangUtil.get("FAMILLY_FLAG_MAX_COUNT");
      }
      
      public static function get ITEM_NO_FIT() : String
      {
         return LangUtil.get("ITEM_NO_FIT");
      }
      
      public static function get CUE_GRID_TYPE_NAMES_JIAZU_1() : String
      {
         return LangUtil.get("CUE_GRID_TYPE_NAMES_JIAZU_1");
      }
      
      public static function get EQUIPMENT_SERIES_DATA() : Array
      {
         return [{
            "name":EQUIPMENT_SERIES_DATA_NAME_1,
            "desc":EQUIPMENT_SERIES_DATA_DESC_1
         },{
            "name":EQUIPMENT_SERIES_DATA_NAME_2,
            "desc":EQUIPMENT_SERIES_DATA_DESC_2
         },{
            "name":EQUIPMENT_SERIES_DATA_NAME_3,
            "desc":EQUIPMENT_SERIES_DATA_DESC_3
         },{
            "name":EQUIPMENT_SERIES_DATA_NAME_4,
            "desc":EQUIPMENT_SERIES_DATA_DESC_4
         }];
      }
      
      public static function get ACTIVITY_STATUS() : String
      {
         return LangUtil.get("ACTIVITY_STATUS");
      }
      
      public static function get WORLD_MAP_CURRENT_MAP_NAME() : String
      {
         return LangUtil.get("WORLD_MAP_CURRENT_MAP_NAME");
      }
      
      public static function get REFRESH_WINDOW_CANCEL() : String
      {
         return LangUtil.get("REFRESH_WINDOW_CANCEL");
      }
      
      public static function get STALL_UPSHELF_WINDOW_UP_SHELF() : String
      {
         return LangUtil.get("STALL_UPSHELF_WINDOW_UP_SHELF");
      }
      
      public static function get KEYBOARD_SHORTCUT_KEY_NPC() : String
      {
         return LangUtil.get("KEYBOARD_SHORTCUT_KEY_NPC");
      }
      
      public static function get ENLARGE_MIJUAN() : String
      {
         return LangUtil.get("ENLARGE_MIJUAN");
      }
      
      public static function get CLICK_SHOW_CHATPANE() : String
      {
         return LangUtil.get("CLICK_SHOW_CHATPANE");
      }
      
      public static function get JINGMAI_SOURCE_HUN_JING_MEN() : String
      {
         return LangUtil.get("JINGMAI_SOURCE_HUN_JING_MEN");
      }
      
      public static function get FAMILLY_MANAGER_JINGYING() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_JINGYING");
      }
      
      public static function get FRIENDCHAT_SEND() : String
      {
         return LangUtil.get("FRIENDCHAT_SEND");
      }
      
      public static function get PRIZE_ACTIVITY_PANEL_HUODONG_JIAN_CHONGZHI() : String
      {
         return LangUtil.get("PRIZE_ACTIVITY_PANEL_HUODONG_JIAN_CHONGZHI");
      }
      
      public static function get AUTOMAIDTIC_START() : String
      {
         return LangUtil.get("AUTOMAIDTIC_START");
      }
      
      public static function get THROUGHALLMAI_WINDOW_HUN_BAMEN() : String
      {
         return LangUtil.get("THROUGHALLMAI_WINDOW_HUN_BAMEN");
      }
      
      public static function get MTOOTIP_MANTIANSHENG() : String
      {
         return LangUtil.get("MTOOTIP_MANTIANSHENG");
      }
      
      public static function get CHARACTOR_EXP_TIP() : String
      {
         return LangUtil.get("CHARACTOR_EXP_TIP");
      }
      
      public static function get TROOP_TAB_BTN_NEARCHARS() : String
      {
         return LangUtil.get("TROOP_TAB_BTN_NEARCHARS");
      }
      
      public static function get SKILL_STATES_REQ_FLOOR() : String
      {
         return LangUtil.get("SKILL_STATES_REQ_FLOOR");
      }
      
      public static function get PVPBTN_PARTY() : String
      {
         return LangUtil.get("PVPBTN_PARTY");
      }
      
      public static function get EQUIPMENT_INCINT() : String
      {
         return LangUtil.get("EQUIPMENT_INCINT");
      }
      
      public static function get REMITMAP_WINDOW_XIAOHAO_ZHIHE() : String
      {
         return LangUtil.get("REMITMAP_WINDOW_XIAOHAO_ZHIHE");
      }
      
      public static function get PERSONAL_SHOP_EXIT_SHOP() : String
      {
         return LangUtil.get("PERSONAL_SHOP_EXIT_SHOP");
      }
      
      public static function get SMALL_MAP_TREASURE_BOX_BTN_TIP() : String
      {
         return LangUtil.get("SMALL_MAP_TREASURE_BOX_BTN_TIP");
      }
      
      public static function get STORAGE_CLEAR() : String
      {
         return LangUtil.get("STORAGE_CLEAR");
      }
      
      public static function get PETWINDOW_TILI() : String
      {
         return LangUtil.get("PETWINDOW_TILI");
      }
      
      public static function get DACHENG_EFFOR_WINDOW_USE_BTN() : String
      {
         return LangUtil.get("DACHENG_EFFOR_WINDOW_USE_BTN");
      }
      
      public static function get GATEINFO_BOSS_NAME() : String
      {
         return LangUtil.get("GATEINFO_BOSS_NAME");
      }
      
      public static function get ITEM_LEVEL_NO_FIT() : String
      {
         return LangUtil.get("ITEM_LEVEL_NO_FIT");
      }
      
      public static function get DIALOG_BTN_DECLINE() : String
      {
         return LangUtil.get("DIALOG_BTN_DECLINE");
      }
      
      public static function get RANK_WINDOW() : String
      {
         return LangUtil.get("RANK_WINDOW");
      }
      
      public static function get CHAR_SECOND_ATTR_DEFENCE() : String
      {
         return LangUtil.get("CHAR_SECOND_ATTR_DEFENCE");
      }
      
      public static function get STALL_LIST_WINDOW_IS_TANWEI_NAME() : String
      {
         return LangUtil.get("STALL_LIST_WINDOW_IS_TANWEI_NAME");
      }
      
      public static function get FAMILLY_MANAGER_BUNENG_DUIZIJI_CAOZUO() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_BUNENG_DUIZIJI_CAOZUO");
      }
      
      public static function get EFFOR_WINDOW_AWARD_ITEM() : String
      {
         return LangUtil.get("EFFOR_WINDOW_AWARD_ITEM");
      }
      
      public static function get PETSTRONGTAB_STRONG_TITLE() : String
      {
         return LangUtil.get("PETSTRONGTAB_STRONG_TITLE");
      }
      
      public static function get FRIEND_SENDED_APPLY_TIP() : String
      {
         return LangUtil.get("FRIEND_SENDED_APPLY_TIP");
      }
      
      public static function get CHAR_FIRST_ATTR_DEFENCE_TIP() : String
      {
         return LangUtil.get("CHAR_FIRST_ATTR_DEFENCE_TIP");
      }
      
      public static function get DATA_CONTENT_2() : String
      {
         return LangUtil.get("DATA_CONTENT_2");
      }
      
      public static function get DATA_CONTENT_3() : String
      {
         return LangUtil.get("DATA_CONTENT_3");
      }
      
      public static function get DATA_CONTENT_4() : String
      {
         return LangUtil.get("DATA_CONTENT_4");
      }
      
      public static function get DATA_CONTENT_5() : String
      {
         return LangUtil.get("DATA_CONTENT_5");
      }
      
      public static function get DATA_CONTENT_6() : String
      {
         return LangUtil.get("DATA_CONTENT_6");
      }
      
      public static function get ACTIVITY_COMPELETE_TEXT() : String
      {
         return LangUtil.get("ACTIVITY_COMPELETE_TEXT");
      }
      
      public static function get DATA_CONTENT_1() : String
      {
         return LangUtil.get("DATA_CONTENT_1");
      }
      
      public static function get DATA_CONTENT_9() : String
      {
         return LangUtil.get("DATA_CONTENT_9");
      }
      
      public static function get DATA_CONTENT_16() : String
      {
         return LangUtil.get("DATA_CONTENT_16");
      }
      
      public static function get DATA_CONTENT_10() : String
      {
         return LangUtil.get("DATA_CONTENT_10");
      }
      
      public static function get DATA_CONTENT_11() : String
      {
         return LangUtil.get("DATA_CONTENT_11");
      }
      
      public static function get DATA_CONTENT_7() : String
      {
         return LangUtil.get("DATA_CONTENT_7");
      }
      
      public static function get DATA_CONTENT_8() : String
      {
         return LangUtil.get("DATA_CONTENT_8");
      }
      
      public static function get FEED_BACK_SUB_TIP() : String
      {
         return LangUtil.get("FEED_BACK_SUB_TIP");
      }
      
      public static function get SORRY_TIAOZHAN() : String
      {
         return LangUtil.get("SORRY_TIAOZHAN");
      }
      
      public static function get DATA_CONTENT_17() : String
      {
         return LangUtil.get("DATA_CONTENT_17");
      }
      
      public static function get QUEST_BTN_GIVE_UP() : String
      {
         return LangUtil.get("QUEST_BTN_GIVE_UP");
      }
      
      public static function get DATA_CONTENT_12() : String
      {
         return LangUtil.get("DATA_CONTENT_12");
      }
      
      public static function get DATA_CONTENT_13() : String
      {
         return LangUtil.get("DATA_CONTENT_13");
      }
      
      public static function get DATA_CONTENT_14() : String
      {
         return LangUtil.get("DATA_CONTENT_14");
      }
      
      public static function get DISTIL_LABEL0() : String
      {
         return LangUtil.get("DISTIL_LABEL0");
      }
      
      public static function get DISTIL_LABEL1() : String
      {
         return LangUtil.get("DISTIL_LABEL1");
      }
      
      public static function get DISTIL_LABEL2() : String
      {
         return LangUtil.get("DISTIL_LABEL2");
      }
      
      public static function get CHAR_WASH_POINT_TIP() : String
      {
         return LangUtil.get("CHAR_WASH_POINT_TIP");
      }
      
      public static function get LEVEL_BUNENG_PEIDAI() : String
      {
         return LangUtil.get("LEVEL_BUNENG_PEIDAI");
      }
      
      public static function get TRADE_SORRY_FAILED() : String
      {
         return LangUtil.get("TRADE_SORRY_FAILED");
      }
      
      public static function get DISTIL_LABEL3() : String
      {
         return LangUtil.get("DISTIL_LABEL3");
      }
      
      public static function get SELECTINFO_WINDOW_TITLE() : String
      {
         return LangUtil.get("SELECTINFO_WINDOW_TITLE");
      }
      
      public static function get BUYEQP_WINDOW_BUY_TYPE() : String
      {
         return LangUtil.get("BUYEQP_WINDOW_BUY_TYPE");
      }
      
      public static function get PERSONAL_SHOP_DEFAULTVALUE_SUBALTERN_NUMBER() : String
      {
         return LangUtil.get("PERSONAL_SHOP_DEFAULTVALUE_SUBALTERN_NUMBER");
      }
      
      public static function get PRIZE_ONLINE_PANE2_SHANGZHOU_TIME() : String
      {
         return LangUtil.get("PRIZE_ONLINE_PANE2_SHANGZHOU_TIME");
      }
      
      public static function get DETAILS_TIMES_MONEY() : String
      {
         return LangUtil.get("DETAILS_TIMES_MONEY");
      }
      
      public static function get GUA_JI_BTN_TIP() : String
      {
         return LangUtil.get("GUA_JI_BTN_TIP");
      }
      
      public static function get CHAR_PICKUP_ITEM_MSG() : String
      {
         return LangUtil.get("CHAR_PICKUP_ITEM_MSG");
      }
      
      public static function get INVENTORY_FULL() : String
      {
         return LangUtil.get("INVENTORY_FULL");
      }
      
      public static function get SKILL_ATTACK_RANGE() : String
      {
         return LangUtil.get("SKILL_ATTACK_RANGE");
      }
      
      public static function get EFFOR_WINDOW_AWARD_DESIGANTION() : String
      {
         return LangUtil.get("EFFOR_WINDOW_AWARD_DESIGANTION");
      }
      
      public static function get FAMILLY_WINDOW_BENZU_BOSS() : String
      {
         return LangUtil.get("FAMILLY_WINDOW_BENZU_BOSS");
      }
      
      public static function get POTONG_XIULI_BTN() : String
      {
         return LangUtil.get("POTONG_XIULI_BTN");
      }
      
      public static function get PRIZE_ACTIVITY_PANEL_TIME() : String
      {
         return LangUtil.get("PRIZE_ACTIVITY_PANEL_TIME");
      }
      
      public static function get FAMILLY_GONGXIAN_WINDOW_GONGXIAN_BOOK() : String
      {
         return LangUtil.get("FAMILLY_GONGXIAN_WINDOW_GONGXIAN_BOOK");
      }
      
      public static function get JINGMAI_SOURCE_HUN_SHENG_MEN() : String
      {
         return LangUtil.get("JINGMAI_SOURCE_HUN_SHENG_MEN");
      }
      
      public static function get DIALOG_BTN_ACCEPT() : String
      {
         return LangUtil.get("DIALOG_BTN_ACCEPT");
      }
      
      public static function get SHOU_LI_JIAN_TISHENG_WINDOW_ZHUYI() : String
      {
         return LangUtil.get("SHOU_LI_JIAN_TISHENG_WINDOW_ZHUYI");
      }
      
      public static function get DISTIL_TITLE() : String
      {
         return LangUtil.get("DISTIL_TITLE");
      }
      
      public static function get ITEM_ATTR_NAME_ATK_SPEED() : String
      {
         return LangUtil.get("ITEM_ATTR_NAME_ATK_SPEED");
      }
      
      public static function get MENU_QIANGHUA() : String
      {
         return LangUtil.get("MENU_QIANGHUA");
      }
      
      public static function get EQUIPMENT_INCACC() : String
      {
         return LangUtil.get("EQUIPMENT_INCACC");
      }
      
      public static function get FAMILLY_MEMBERS_TUICHU_JIAZU_OK() : String
      {
         return LangUtil.get("FAMILLY_MEMBERS_TUICHU_JIAZU_OK");
      }
      
      public static function get FAMILLY_MANAGER_CHAKAN_ZUZHANG() : String
      {
         return LangUtil.get("FAMILLY_MANAGER_CHAKAN_ZUZHANG");
      }
      
      public static function get LINGQU_SHOUYI_RUXIA() : String
      {
         return LangUtil.get("LINGQU_SHOUYI_RUXIA");
      }
      
      public static function get CHARACTOR_MP_TIP() : String
      {
         return LangUtil.get("CHARACTOR_MP_TIP");
      }
      
      public static function get SMALL_MAP_SHIELD_TIP() : String
      {
         return LangUtil.get("SMALL_MAP_SHIELD_TIP");
      }
      
      public static function get FU_HUO_SECOND() : String
      {
         return LangUtil.get("FU_HUO_SECOND");
      }
      
      public static function get EQUIPMENT_ASSORT_UNTANNED() : String
      {
         return LangUtil.get("EQUIPMENT_ASSORT_UNTANNED");
      }
      
      public static function get JINGMAI_SOURCE_DU_MEN() : String
      {
         return LangUtil.get("JINGMAI_SOURCE_DU_MEN");
      }
      
      public static function get PROM_ZQ_GET() : String
      {
         return LangUtil.get("PROM_ZQ_GET");
      }
      
      public static function get ITEM_WINDOW_SHOW_ITEM_TIP() : String
      {
         return LangUtil.get("ITEM_WINDOW_SHOW_ITEM_TIP");
      }
      
      public static function get PETWINDOW_FUSHEN_OPERATION_PROMPT_1() : String
      {
         return LangUtil.get("PETWINDOW_FUSHEN_OPERATION_PROMPT_1");
      }
      
      public static function get PETINFOWINDOW_CHENG_ZHANG_QIAN_lI_ZONG_ZHI() : String
      {
         return LangUtil.get("PETINFOWINDOW_CHENG_ZHANG_QIAN_lI_ZONG_ZHI");
      }
      
      public static function get ACTIVITY_TIME_NEXT() : String
      {
         return LangUtil.get("ACTIVITY_TIME_NEXT");
      }
      
      public static function get GUAJI_BATTLE_SETTING() : String
      {
         return LangUtil.get("GUAJI_BATTLE_SETTING");
      }
      
      public static function get FRIEND_SHOP() : String
      {
         return LangUtil.get("FRIEND_SHOP");
      }
      
      public static function get MTOOTIP_ENDURE() : String
      {
         return LangUtil.get("MTOOTIP_ENDURE");
      }
      
      public static function get COPY_CELL_SINGLE() : String
      {
         return LangUtil.get("COPY_CELL_SINGLE");
      }
      
      public static function get FRIEND_SENDED_INVITE_TIP() : String
      {
         return LangUtil.get("FRIEND_SENDED_INVITE_TIP");
      }
      
      public static function get ZUGONGLING_WINDOW_TITLE() : String
      {
         return LangUtil.get("ZUGONGLING_WINDOW_TITLE");
      }
      
      public static function get FOUND_ROAD_MOVE_BUTTON() : String
      {
         return LangUtil.get("FOUND_ROAD_MOVE_BUTTON");
      }
      
      public static function get KEYBOARD_SCHEME_PREFIX() : String
      {
         return LangUtil.get("KEYBOARD_SCHEME_PREFIX");
      }
      
      public static function get KEYBOARD_SCHEME_SAVE() : String
      {
         return LangUtil.get("KEYBOARD_SCHEME_SAVE");
      }
      
      public static function get KEYBOARD_SCHEME_EMPTY_SUFFIX() : String
      {
         return LangUtil.get("KEYBOARD_SCHEME_EMPTY_SUFFIX");
      }
      
      public static function get KEYBOARD_SCHEME_EMPTY_NOTICE() : String
      {
         return LangUtil.get("KEYBOARD_SCHEME_EMPTY_NOTICE");
      }
      
      public static function get KEYBOARD_SCHEME_SAVED_NOTICE() : String
      {
         return LangUtil.get("KEYBOARD_SCHEME_SAVED_NOTICE");
      }
      
      public static function get KEYBOARD_SCHEME_SAVE_CONFIRM() : String
      {
         return LangUtil.get("KEYBOARD_SCHEME_SAVE_CONFIRM");
      }
   }
}

