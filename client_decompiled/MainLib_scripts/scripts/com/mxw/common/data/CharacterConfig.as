package com.mxw.common.data
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.KeyDef;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import flash.utils.Dictionary;
   
   public class CharacterConfig extends GuaJiSettingInfoData
   {
      
      public var forbidFamilyInvite:Boolean;
      
      public var forbidTroopInvite:Boolean;
      
      public var closeCommitQuest:Boolean;
      
      public var forbidWhisper:Boolean;
      
      public var forbidTradeInvite:Boolean;
      
      public var banghuiAutoEnterFlagWindow:Boolean = false;
      
      public var banghuiAutoAcceptInvite:Boolean = true;
      
      public var troopAutoAcceptApply:Boolean = true;
      
      public var keyData:Object;
      
      public var keySchemes:Object = {};
      
      public var activeKeyScheme:int = 1;
      
      public var forbidAddFriend:Boolean;
      
      public var hidePetTransformAppearance:Boolean;
      
      public var splitEquipExtraTooltip:Boolean = true;
      
      public var equipExtraTooltipColumns:int = 4;
      
      public var bgmVolume:Number = 1;
      
      public var sfxVolume:Number = 1;
      
      public var hideCharAnimation:Boolean;
      
      public var hideCharName:Boolean;
      
      public var hideOthersSkillEffect:Boolean;
      
      public var forbidEarthQuake:Boolean;
      
      public var forbidHeartBreak:Boolean;
      
      public var hideQuestTrackPane:Boolean;
      
      public var hideTroopInfoPane:Boolean;
      
      public var forbidMapBackgoundMusic:Boolean;
      
      public var forbidActionVoice:Boolean;
      
      public var isCloseLingQiTeXiao:Boolean;
      
      public var simplifiedChinese:Boolean = true;
      
      public var mapData:Object = {};
      
      public var banghuiAutoAcceptMember:Boolean = true;
      
      public var troopAutoAcceptInvite:Boolean = true;
      
      public function CharacterConfig()
      {
         super();
      }
      
      public static function getInstance() : CharacterConfig
      {
         return InstanceManager.createSingletonInstance(CharacterConfig);
      }
      
      public function updateDefaultSkill(param1:int) : void
      {
         autoSkillId = param1;
      }
      
      public function updateKeyData(param1:Dictionary) : void
      {
         this.keyData = KeyDef.dictToObj(param1);
      }
      
      public function initKeySchemes(param1:Object, param2:Dictionary, param3:int) : void
      {
         var _loc4_:int = 0;
         var _loc5_:Boolean = false;
         this.keySchemes = param1 != null ? param1 : {};
         _loc4_ = 1;
         while(_loc4_ <= 5)
         {
            if(this.keySchemes[_loc4_] != null)
            {
               _loc5_ = true;
               break;
            }
            _loc4_++;
         }
         if(!_loc5_ && param2 != null)
         {
            this.saveKeyScheme(1,param2);
         }
         this.activeKeyScheme = param3 >= 1 && param3 <= 5 && this.hasKeyScheme(param3) ? param3 : 1;
      }
      
      public function hasKeyScheme(param1:int) : Boolean
      {
         return param1 >= 1 && param1 <= 5 && this.keySchemes != null && this.keySchemes[param1] != null;
      }
      
      public function getKeyScheme(param1:int) : Dictionary
      {
         if(!this.hasKeyScheme(param1))
         {
            return null;
         }
         return KeyDef.objToDict(this.keySchemes[param1]);
      }
      
      public function saveKeyScheme(param1:int, param2:Dictionary) : void
      {
         if(param1 < 1 || param1 > 5 || param2 == null)
         {
            return;
         }
         if(this.keySchemes == null)
         {
            this.keySchemes = {};
         }
         this.keySchemes[param1] = KeyDef.dictToObj(param2);
      }
      
      public function updateGuaji(param1:GuaJiSettingInfoData) : void
      {
         auotReplyHpType = param1.auotReplyHpType;
         auotReplyHpValue = param1.auotReplyHpValue;
         auotReplyMpType = param1.auotReplyMpType;
         auotReplyMpValue = param1.auotReplyMpValue;
         autoAvoidBoss = param1.autoAvoidBoss;
         autoBattleRange = param1.autoBattleRange;
         autoBattleTime = param1.autoBattleTime;
         autoSellPickedEquip = param1.autoSellPickedEquip;
         autoChongWuEat = param1.autoChongWuEat;
         autoChongwuSkillId = param1.autoChongwuSkillId;
         autoChongWuSkillType = param1.autoChongWuSkillType;
         autoCollect = param1.autoCollect;
         autoDaZuo = param1.autoDaZuo;
         autoReply = param1.autoReply;
         autoReplyHp = param1.autoReplyHp;
         autoReplyMp = param1.autoReplyMp;
         autoUpgradeSkill = param1.autoUpgradeSkill;
         autoSkillId = param1.autoSkillId;
         autoSkillType = param1.autoSkillType;
         autoUseChongWuEpDrug = param1.autoUseChongWuEpDrug;
         autoUseEpDrug = param1.autoUseEpDrug;
         autoUseZhenQiDrug = param1.autoUseZhenQiDrug;
         unlimitedAutoBattleTime = param1.unlimitedAutoBattleTime;
         autoWulinEffect = param1.autoWulinEffect;
         autoZhanYiEffect = param1.autoZhanYiEffect;
         autoShouhu = param1.autoShouhu;
         autoZaiSheng = param1.autoZaiSheng;
         autoZhangXian = param1.autoZhangXian;
         collectLevel = param1.collectLevel;
         collectLevelType = param1.collectLevelType;
         collectProfession = param1.collectProfession;
         collectQuality = param1.collectQuality;
         isCollectCaiLiao = param1.isCollectCaiLiao;
         isCollectDrug = param1.isCollectDrug;
         isCollectMoney = param1.isCollectMoney;
         isCollectOthers = param1.isCollectOthers;
         isCollectQuestion = param1.isCollectQuestion;
         hidePetTransformAppearance = param1.hidePetTransformAppearance;
      }
      
      public function synch() : void
      {
         API.client.requestUpdateCharConfig(this.toSyncObject());
      }
      
      public function toSyncObject() : Object
      {
         var _loc1_:Object = {};
         _loc1_.isCollectMoney = isCollectMoney;
         _loc1_.autoSellPickedEquip = autoSellPickedEquip;
         _loc1_.collectLevel = collectLevel;
         _loc1_.autoReply = autoReply;
         _loc1_.autoUpgradeSkill = autoUpgradeSkill;
         _loc1_.autoChongWuEat = autoChongWuEat;
         _loc1_.autoUseZhenQiDrug = autoUseZhenQiDrug;
         _loc1_.autoZhangXian = autoZhangXian;
         _loc1_.autoZhanYiEffect = autoZhanYiEffect;
         _loc1_.auotReplyHpType = auotReplyHpType;
         _loc1_.isCollectCaiLiao = isCollectCaiLiao;
         _loc1_.autoAvoidBoss = autoAvoidBoss;
         _loc1_.autoChongwuSkillId = autoChongwuSkillId;
         _loc1_.isCollectOthers = isCollectOthers;
         _loc1_.autoSkillId = autoSkillId;
         _loc1_.isCollectQuestion = isCollectQuestion;
         _loc1_.autoBattleTime = autoBattleTime;
         _loc1_.unlimitedAutoBattleTime = unlimitedAutoBattleTime;
         _loc1_.autoWulinEffect = autoWulinEffect;
         _loc1_.autoBattleRange = autoBattleRange;
         _loc1_.auotReplyHpValue = auotReplyHpValue;
         _loc1_.autoSkillType = autoSkillType;
         _loc1_.auotReplyMpType = auotReplyMpType;
         _loc1_.autoZaiSheng = autoZaiSheng;
         _loc1_.collectLevelType = collectLevelType;
         _loc1_.collectProfession = collectProfession;
         _loc1_.autoShouhu = autoShouhu;
         _loc1_.autoChongWuSkillType = autoChongWuSkillType;
         _loc1_.isCollectDrug = isCollectDrug;
         _loc1_.autoReplyHp = autoReplyHp;
         _loc1_.autoDaZuo = autoDaZuo;
         _loc1_.autoUseEpDrug = autoUseEpDrug;
         _loc1_.autoUseChongWuEpDrug = autoUseChongWuEpDrug;
         _loc1_.collectQuality = collectQuality;
         _loc1_.autoCollect = autoCollect;
         _loc1_.auotReplyMpValue = auotReplyMpValue;
         _loc1_.autoReplyMp = autoReplyMp;
         _loc1_.forbidFamilyInvite = forbidFamilyInvite;
         _loc1_.forbidTroopInvite = forbidTroopInvite;
         _loc1_.closeCommitQuest = closeCommitQuest;
         _loc1_.forbidWhisper = forbidWhisper;
         _loc1_.forbidTradeInvite = forbidTradeInvite;
         _loc1_.banghuiAutoEnterFlagWindow = banghuiAutoEnterFlagWindow;
         _loc1_.banghuiAutoAcceptInvite = banghuiAutoAcceptInvite;
         _loc1_.troopAutoAcceptApply = troopAutoAcceptApply;
         _loc1_.keyData = keyData;
         _loc1_.keySchemes = keySchemes;
         _loc1_.activeKeyScheme = activeKeyScheme;
         _loc1_.forbidAddFriend = forbidAddFriend;
         _loc1_.hidePetTransformAppearance = hidePetTransformAppearance;
         _loc1_.splitEquipExtraTooltip = splitEquipExtraTooltip;
         _loc1_.equipExtraTooltipColumns = equipExtraTooltipColumns;
         _loc1_.bgmVolume = bgmVolume;
         _loc1_.sfxVolume = sfxVolume;
         _loc1_.hideCharAnimation = hideCharAnimation;
         _loc1_.hideCharName = hideCharName;
         _loc1_.hideOthersSkillEffect = hideOthersSkillEffect;
         _loc1_.forbidEarthQuake = forbidEarthQuake;
         _loc1_.forbidHeartBreak = forbidHeartBreak;
         _loc1_.hideQuestTrackPane = hideQuestTrackPane;
         _loc1_.hideTroopInfoPane = hideTroopInfoPane;
         _loc1_.forbidMapBackgoundMusic = forbidMapBackgoundMusic;
         _loc1_.forbidActionVoice = forbidActionVoice;
         _loc1_.isCloseLingQiTeXiao = isCloseLingQiTeXiao;
         _loc1_.simplifiedChinese = simplifiedChinese;
         _loc1_.mapData = mapData;
         _loc1_.banghuiAutoAcceptMember = banghuiAutoAcceptMember;
         _loc1_.troopAutoAcceptInvite = troopAutoAcceptInvite;
         return _loc1_;
      }
   }
}

