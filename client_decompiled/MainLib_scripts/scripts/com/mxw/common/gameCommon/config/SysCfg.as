package com.mxw.common.gameCommon.config
{
   import com.mxw.common.API;
   import com.mxw.common.data.CharacterConfig;
   import com.mxw.common.data.GuaJiSettingInfoData;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.ui.UIConfig;
   
   public class SysCfg
   {
      
      private var _forbidBanghuiInvite:Boolean;
      
      private var _hideTroopInfoPane:Boolean;
      
      private var _hideQuestTrackPane:Boolean;
      
      private var _isCloseLingQiTeXiao:Boolean;
      
      private var _forbidMapBackgoundMusic:Boolean;
      
      private var _forbidFriendInvite:Boolean;
      
      private var _hideCharAnimation:Boolean;
      
      private var _hideOthersSkillEffect:Boolean;
      
      private var _hideSelfSkillEffect:Boolean;
      
      private var _forbidEarthQuake:Boolean = true;
      
      private var _closeCommitQuest:Boolean;
      
      private var _hideCharName:Boolean;
      
      private var _forbidTroopInvite:Boolean;
      
      private var _guajiConfig:GuaJiSettingInfoData;
      
      private var _forbidTradeInvite:Boolean;
      
      private var _forbidHeartBreak:Boolean;
      
      private var _forbidActionVoice:Boolean;
      
      private var _forbidSiLiao:Boolean;
      
      private var _hidePetTransformAppearance:Boolean;
      
      private var _splitEquipExtraTooltip:Boolean = true;
      
      private var _equipExtraTooltipColumns:int = 4;
      
      private var _bgmVolume:Number = 1;
      
      private var _sfxVolume:Number = 1;
      
      private var _loadingCloudConfig:Boolean;
      
      public function SysCfg()
      {
         super();
      }
      
      public static function getInstance() : SysCfg
      {
         return InstanceManager.createSingletonInstance(SysCfg);
      }
      
      public function get hideTroopInfoPane() : Boolean
      {
         return this._hideTroopInfoPane;
      }
      
      public function get splitEquipExtraTooltip() : Boolean
      {
         return this._splitEquipExtraTooltip;
      }
      
      public function set splitEquipExtraTooltip(param1:Boolean) : void
      {
         if(this._splitEquipExtraTooltip == param1)
         {
            return;
         }
         this._splitEquipExtraTooltip = param1;
         CharacterConfig.getInstance().splitEquipExtraTooltip = param1;
         CharacterConfig.getInstance().synch();
      }
      
      public function get equipExtraTooltipColumns() : int
      {
         return this._equipExtraTooltipColumns;
      }
      
      public function set equipExtraTooltipColumns(param1:int) : void
      {
         param1 = param1 == 3 ? 3 : 4;
         if(this._equipExtraTooltipColumns == param1)
         {
            return;
         }
         this._equipExtraTooltipColumns = param1;
         CharacterConfig.getInstance().equipExtraTooltipColumns = param1;
         CharacterConfig.getInstance().synch();
      }
      
      public function initConfig() : void
      {
         var _loc1_:CharacterConfig = CharacterConfig.getInstance();
         this._forbidSiLiao = _loc1_.forbidWhisper;
         this._forbidFriendInvite = _loc1_.forbidAddFriend;
         this._forbidTradeInvite = _loc1_.forbidTradeInvite;
         this._forbidBanghuiInvite = _loc1_.forbidFamilyInvite;
         this._forbidTroopInvite = _loc1_.forbidTroopInvite;
         this._closeCommitQuest = _loc1_.closeCommitQuest;
         this._hidePetTransformAppearance = _loc1_.hidePetTransformAppearance;
         this._splitEquipExtraTooltip = _loc1_.splitEquipExtraTooltip;
         this._equipExtraTooltipColumns = _loc1_.equipExtraTooltipColumns == 3 ? 3 : 4;
         this._loadingCloudConfig = true;
         this.hideCharAnimation = _loc1_.hideCharAnimation;
         this.hideCharName = _loc1_.hideCharName;
         this.hideOthersSkillEffect = _loc1_.hideOthersSkillEffect;
         this.forbidEarthQuake = _loc1_.forbidEarthQuake;
         this.forbidHeartBreak = _loc1_.forbidHeartBreak;
         this.hideQuestTrackPane = _loc1_.hideQuestTrackPane;
         this.hideTroopInfoPane = _loc1_.hideTroopInfoPane;
         this.forbidMapBackgoundMusic = _loc1_.forbidMapBackgoundMusic;
         this.forbidActionVoice = _loc1_.forbidActionVoice;
         this.bgmVolume = _loc1_.bgmVolume;
         this.sfxVolume = _loc1_.sfxVolume;
         this.isCloseLingQiTeXiao = _loc1_.isCloseLingQiTeXiao;
         this._loadingCloudConfig = false;
         if(API.ui.content.systemConfigWindow)
         {
            API.ui.content.systemConfigWindow.setHidePetTransformAppearanceCheckBox(this._hidePetTransformAppearance);
         }
      }
      
      private function saveCloudConfig() : void
      {
         if(this._loadingCloudConfig)
         {
            return;
         }
         var _loc1_:CharacterConfig = CharacterConfig.getInstance();
         _loc1_.hideCharAnimation = this._hideCharAnimation;
         _loc1_.hideCharName = this._hideCharName;
         _loc1_.hideOthersSkillEffect = this._hideOthersSkillEffect;
         _loc1_.forbidEarthQuake = this._forbidEarthQuake;
         _loc1_.forbidHeartBreak = this._forbidHeartBreak;
         _loc1_.hideQuestTrackPane = this._hideQuestTrackPane;
         _loc1_.hideTroopInfoPane = this._hideTroopInfoPane;
         _loc1_.forbidMapBackgoundMusic = this._forbidMapBackgoundMusic;
         _loc1_.forbidActionVoice = this._forbidActionVoice;
         _loc1_.bgmVolume = this._bgmVolume;
         _loc1_.sfxVolume = this._sfxVolume;
         _loc1_.isCloseLingQiTeXiao = this._isCloseLingQiTeXiao;
         _loc1_.synch();
      }
      
      public function set hideTroopInfoPane(param1:Boolean) : void
      {
         this._hideTroopInfoPane = param1;
         if(API.dataCenter.isInTroop(API.dataCenter.stats.id))
         {
            API.ui.content.setDOShow(UIConfig.TROOP_HP_PANE_F,!param1);
            if(!param1 && API.dataCenter.partyStatus && API.dataCenter.partyStatus.partyCharacters.length > 0)
            {
               API.ui.updataTroopStatus(API.dataCenter.partyStatus);
            }
         }
         if(API.ui.content.troopWindow)
         {
            API.ui.content.troopWindow.isShowHPPane = !param1;
         }
         if(API.ui.content.systemConfigWindow)
         {
            API.ui.content.systemConfigWindow.hideTroopHPPaneCheckBox.selected = param1;
         }
         this.saveCloudConfig();
      }
      
      public function get forbidHeartBreak() : Boolean
      {
         return this._forbidHeartBreak;
      }
      
      public function get forbidSiLiao() : Boolean
      {
         return this._forbidSiLiao;
      }
      
      public function set isCloseLingQiTeXiao(param1:Boolean) : void
      {
         this._isCloseLingQiTeXiao = param1;
         API.characterHandler.showLingQi(!param1);
         if(API.ui.content.systemConfigWindow)
         {
            API.ui.content.systemConfigWindow.closeLingQiTeXiaoCheckBox.selected = param1;
         }
         this.saveCloudConfig();
      }
      
      public function get guajiConfig() : GuaJiSettingInfoData
      {
         return this._guajiConfig;
      }
      
      public function set forbidTroopInvite(param1:Boolean) : void
      {
         if(param1 != this._forbidTroopInvite)
         {
            this._forbidTroopInvite = param1;
            CharacterConfig.getInstance().forbidTroopInvite = param1;
            CharacterConfig.getInstance().synch();
         }
      }
      
      public function set forbidHeartBreak(param1:Boolean) : void
      {
         if(param1 != this._forbidHeartBreak)
         {
            this._forbidHeartBreak = param1;
            if(param1)
            {
               API.world.showHeartBreak(false);
            }
            else
            {
               API.dataCenter.updateHeartBreak();
            }
            this.saveCloudConfig();
         }
      }
      
      public function set forbidMapBackgoundMusic(param1:Boolean) : void
      {
         this._forbidMapBackgoundMusic = param1;
         API.mp3Player.volume = param1 ? 0 : this._bgmVolume;
         if(API.ui.content.systemConfigWindow)
         {
            API.ui.content.systemConfigWindow.closeMapMusicCheckBox.selected = param1;
         }
         this.checkMusicCheckBox();
         this.saveCloudConfig();
      }
      
      public function set closeCommitQuest(param1:Boolean) : void
      {
         if(param1 != this._closeCommitQuest)
         {
            this._closeCommitQuest = param1;
            CharacterConfig.getInstance().closeCommitQuest = param1;
            CharacterConfig.getInstance().synch();
         }
      }
      
      public function set guajiConfig(param1:GuaJiSettingInfoData) : void
      {
         this._guajiConfig = param1;
      }
      
      public function set forbidSiLiao(param1:Boolean) : void
      {
         if(param1 != this._forbidSiLiao)
         {
            this._forbidSiLiao = param1;
            CharacterConfig.getInstance().forbidWhisper = param1;
            CharacterConfig.getInstance().synch();
         }
      }
      
      public function get hideCharAnimation() : Boolean
      {
         return this._hideCharAnimation;
      }
      
      public function set forbidTradeInvite(param1:Boolean) : void
      {
         if(param1 != this._forbidTradeInvite)
         {
            this._forbidTradeInvite = param1;
            CharacterConfig.getInstance().forbidTradeInvite = param1;
            CharacterConfig.getInstance().synch();
         }
      }
      
      public function get forbidBanghuiInvite() : Boolean
      {
         return this._forbidBanghuiInvite;
      }
      
      public function get hideOthersSkillEffect() : Boolean
      {
         return this._hideOthersSkillEffect;
      }
      
      public function get hideSelfSkillEffect() : Boolean
      {
         return this._hideSelfSkillEffect;
      }
      
      public function set hideSelfSkillEffect(param1:Boolean) : void
      {
         this._hideSelfSkillEffect = param1;
      }
      
      public function set hideCharName(param1:Boolean) : void
      {
         if(this._hideCharName != param1)
         {
            this._hideCharName = param1;
            API.characterHandler.showOtherCharacterName = !param1;
            API.petHandler.showOtherPetName = !param1;
            if(API.ui.content.systemConfigWindow)
            {
               API.ui.content.systemConfigWindow.hideOtherCharNameCheckBox.selected = param1;
            }
            this.checkCharPicAndNameCheckBox();
            this.saveCloudConfig();
         }
      }
      
      private function checkMusicCheckBox() : void
      {
         if(this.forbidMapBackgoundMusic == this.forbidActionVoice)
         {
            API.ui.content.smallMapWindow.setVoiceBtnSelected(this.forbidMapBackgoundMusic);
         }
      }
      
      public function set forbidEarthQuake(param1:Boolean) : void
      {
         this._forbidEarthQuake = param1;
         this.saveCloudConfig();
      }
      
      public function get isCloseLingQiTeXiao() : Boolean
      {
         return this._isCloseLingQiTeXiao;
      }
      
      public function get forbidTroopInvite() : Boolean
      {
         return this._forbidTroopInvite;
      }
      
      public function set forbidActionVoice(param1:Boolean) : void
      {
         this._forbidActionVoice = param1;
         API.soundPlayer.mute = param1;
         if(API.ui.content.systemConfigWindow)
         {
            API.ui.content.systemConfigWindow.closeActionMusicCheckBox.selected = param1;
         }
         this.checkMusicCheckBox();
         this.saveCloudConfig();
      }
      
      public function get bgmVolume() : Number
      {
         return this._bgmVolume;
      }
      
      public function set bgmVolume(param1:Number) : void
      {
         this.previewBgmVolume(param1);
         this.saveCloudConfig();
      }
      
      public function previewBgmVolume(param1:Number) : void
      {
         this._bgmVolume = Math.max(0,Math.min(1,param1));
         API.mp3Player.volume = this._forbidMapBackgoundMusic ? 0 : this._bgmVolume;
      }
      
      public function get sfxVolume() : Number
      {
         return this._sfxVolume;
      }
      
      public function set sfxVolume(param1:Number) : void
      {
         this.previewSfxVolume(param1);
         this.saveCloudConfig();
      }
      
      public function previewSfxVolume(param1:Number) : void
      {
         this._sfxVolume = Math.max(0,Math.min(1,param1));
         API.soundPlayer.volume = this._sfxVolume;
      }
      
      public function get forbidMapBackgoundMusic() : Boolean
      {
         return this._forbidMapBackgoundMusic;
      }
      
      public function get closeCommitQuest() : Boolean
      {
         return this._closeCommitQuest;
      }
      
      public function set hideCharAnimation(param1:Boolean) : void
      {
         if(this._hideCharAnimation != param1)
         {
            this._hideCharAnimation = param1;
            API.characterHandler.showOtherCharacter = !param1;
            API.petHandler.showOtherPet = !param1;
            if(API.ui.content.systemConfigWindow)
            {
               API.ui.content.systemConfigWindow.hideOtherCharPicCheckBox.selected = param1;
            }
            this.checkCharPicAndNameCheckBox();
            this.saveCloudConfig();
         }
      }
      
      public function get forbidTradeInvite() : Boolean
      {
         return this._forbidTradeInvite;
      }
      
      public function get forbidEarthQuake() : Boolean
      {
         return this._forbidEarthQuake;
      }
      
      public function get hideCharName() : Boolean
      {
         return this._hideCharName;
      }
      
      public function set hideQuestTrackPane(param1:Boolean) : void
      {
         this._hideQuestTrackPane = param1;
         API.ui.content.setDOShow2(API.ui.content.questTrackerWindow,!param1);
         this.saveCloudConfig();
      }
      
      public function get forbidActionVoice() : Boolean
      {
         return this._forbidActionVoice;
      }
      
      public function set forbidBanghuiInvite(param1:Boolean) : void
      {
         if(param1 != this._forbidBanghuiInvite)
         {
            this._forbidBanghuiInvite = param1;
            CharacterConfig.getInstance().forbidFamilyInvite = param1;
            CharacterConfig.getInstance().synch();
         }
      }
      
      public function get hideQuestTrackPane() : Boolean
      {
         return this._hideQuestTrackPane;
      }
      
      public function set forbidFriendInvite(param1:Boolean) : void
      {
         if(param1 != this._forbidFriendInvite)
         {
            this._forbidFriendInvite = param1;
            CharacterConfig.getInstance().forbidAddFriend = param1;
            CharacterConfig.getInstance().synch();
         }
      }
      
      private function checkCharPicAndNameCheckBox() : void
      {
         if(this.hideCharAnimation && this.hideCharName && this.hideOthersSkillEffect || !this.hideCharAnimation && !this.hideCharName && !this.hideOthersSkillEffect)
         {
            API.ui.content.smallMapWindow.setShieldBtnSelected(this.hideCharAnimation);
         }
      }
      
      public function set hideOthersSkillEffect(param1:Boolean) : void
      {
         if(this._hideOthersSkillEffect != param1)
         {
            this._hideOthersSkillEffect = param1;
            if(API.ui.content.systemConfigWindow)
            {
               API.ui.content.systemConfigWindow.hideOtherSkillEffectCheckBox.selected = param1;
            }
            this.checkCharPicAndNameCheckBox();
            this.saveCloudConfig();
         }
      }
      
      public function get forbidFriendInvite() : Boolean
      {
         return this._forbidFriendInvite;
      }
      
      public function get hidePetTransformAppearance() : Boolean
      {
         return this._hidePetTransformAppearance;
      }
      
      public function set hidePetTransformAppearance(param1:Boolean) : void
      {
         if(this._hidePetTransformAppearance != param1)
         {
            this._hidePetTransformAppearance = param1;
            CharacterConfig.getInstance().hidePetTransformAppearance = param1;
            CharacterConfig.getInstance().synch();
            if(API.ui.content.systemConfigWindow)
            {
               API.ui.content.systemConfigWindow.setHidePetTransformAppearanceCheckBox(param1);
            }
            API.petHandler.refreshLocalPetAppearance();
         }
      }
   }
}

