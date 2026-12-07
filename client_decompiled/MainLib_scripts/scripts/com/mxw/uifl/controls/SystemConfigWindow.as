package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.KeyDef;
   import com.mxw.common.gameCommon.config.SysCfg;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.api.ISystemConfigWindow;
   import com.mxw.uifl.base.controls.Box;
   import com.mxw.uifl.base.controls.MCheckBox;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MTabButton;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.utils.KeyUtil;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.utils.Dictionary;
   
   public class SystemConfigWindow extends MWindow implements ISystemConfigWindow
   {
      
      public var forbidWhisperTipText:MLabel;
      
      public var hideTroopHPPaneCheckBox:MCheckBox;
      
      public var closeMapMusicCheckBox:MCheckBox;
      
      public var tabBtn1:MTabButton;
      
      public var tabBtn2:MTabButton;
      
      public var hideZhenPingCheckBox:MCheckBox;
      
      public var forbidTroopInviteCheckBox:MCheckBox;
      
      public var forbidFamilyInviteCheckBox:MCheckBox;
      
      public var forbidWhisperCheckBox:MCheckBox;
      
      public var closeLingQiTeXiaoCheckBox:MCheckBox;
      
      public var hideZhenPingTipText:MLabel;
      
      public var hideXinTiaoTipText:MLabel;
      
      public var hideQuestTrackerWindowCheckBox:MCheckBox;
      
      public var forbidAddFriendCheckBox:MCheckBox;
      
      public var forbidTradeInviteCheckBox:MCheckBox;
      
      public var hideOtherSkillEffectCheckBox:MCheckBox;
      
      public var closeCommitQuestCheckBox:MCheckBox;
      
      public var hidePetTransformAppearanceCheckBox:MCheckBox;
      
      public var hideXinTiaoCheckBox:MCheckBox;
      
      public var hideOtherCharPicCheckBox:MCheckBox;
      
      public var hideOtherCharTipText1:TextField;
      
      public var forbidTradeInviteTipText:MLabel;
      
      public var hideOtherCharNameCheckBox:MCheckBox;
      
      public var hideOtherSkillEffectTipText:MLabel;
      
      public var hideOtherCharNameTipText:MLabel;
      
      public var hideOtherCharTipText:MLabel;
      
      public var closeMapMusicTipText:MLabel;
      
      public var closeActionMusicTipText:MLabel;
      
      public var closeActionMusicCheckBox:MCheckBox;
      
      public var forbidAddFriendTipText:MLabel;
      
      public var specialSettingTabBtn:MTabButton;
      
      public var hideSelfSkillEffectCheckBox:MCheckBox;
      
      public var hideAllSkillEffectCheckBox:MCheckBox;
      
      public var splitEquipExtraTooltipCheckBox:MCheckBox;
      
      public var equipExtraTooltipThreeColumnsCheckBox:MCheckBox;
      
      public var equipExtraTooltipFourColumnsCheckBox:MCheckBox;
      
      public var bgmVolumeSlider:Sprite;
      
      public var sfxVolumeSlider:Sprite;
      
      private var activeVolumeSlider:Sprite;
      
      private var _mainPageObjects:Array;
      
      private var _specialPageObjects:Array;
      
      private var _hideOtherCharBox:Box;
      
      public function SystemConfigWindow()
      {
         super();
         this.init();
      }
      
      private function __setKeyboarWindowVisible(param1:MouseEvent) : void
      {
         API.ui.content.setKeyboardWindowvisible();
      }
      
      private function init() : void
      {
         title = CN.SYSTEM_CONFIG;
         this.closeLingQiTeXiaoCheckBox = new MCheckBoxF();
         this.closeLingQiTeXiaoCheckBox.textColor = UIConfig.UI_WHITE;
         this.closeLingQiTeXiaoCheckBox.x = this.forbidWhisperCheckBox.x;
         this.closeLingQiTeXiaoCheckBox.y = this.forbidWhisperCheckBox.y;
         addChild(this.closeLingQiTeXiaoCheckBox);
         this.closeCommitQuestCheckBox = new MCheckBoxF();
         this.closeCommitQuestCheckBox.textColor = UIConfig.UI_WHITE;
         this.closeCommitQuestCheckBox.x = this.closeLingQiTeXiaoCheckBox.x;
         this.closeCommitQuestCheckBox.y = this.closeLingQiTeXiaoCheckBox.y + 27;
         this.closeCommitQuestCheckBox.addEventListener(MouseEvent.CLICK,this.__clickCloseCommitQuestChenkBoxHandler);
         addChild(this.closeCommitQuestCheckBox);
         this.hidePetTransformAppearanceCheckBox = new MCheckBoxF();
         this.hidePetTransformAppearanceCheckBox.textColor = UIConfig.UI_WHITE;
         this.hidePetTransformAppearanceCheckBox.addEventListener(MouseEvent.CLICK,this.__hidePetTransformAppearance,false,0,true);
         addChild(this.hidePetTransformAppearanceCheckBox);
         this.setText();
         this.setStyle();
         this.setEventListener();
         var _loc1_:Array = [this.forbidWhisperCheckBox,this.forbidWhisperTipText,this.forbidAddFriendCheckBox,this.forbidAddFriendTipText,this.forbidTradeInviteCheckBox,this.forbidTradeInviteTipText,this.forbidFamilyInviteCheckBox,this.forbidTroopInviteCheckBox];
         var _loc2_:int = int(_loc1_.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc1_[_loc3_].y += 25 * 2;
            _loc3_++;
         }
         this.createSpecialSettingPage();
      }
      
      private function createSpecialSettingPage() : void
      {
         this.specialSettingTabBtn = new SystemConfigWindowMTabButtonF();
         this.specialSettingTabBtn.isScale9Grid = false;
         this.specialSettingTabBtn.width = 59;
         this.specialSettingTabBtn.text = "特殊设置";
         this.specialSettingTabBtn.x = this.tabBtn2.x + this.tabBtn2.width + 1;
         this.specialSettingTabBtn.y = this.tabBtn2.y;
         addChild(this.specialSettingTabBtn);
         this.hideSelfSkillEffectCheckBox = new MCheckBoxF();
         this.hideSelfSkillEffectCheckBox.textColor = UIConfig.UI_WHITE;
         this.hideSelfSkillEffectCheckBox.upTextColor = 16777215;
         this.hideSelfSkillEffectCheckBox.x = this.hideOtherSkillEffectCheckBox.x;
         this.hideSelfSkillEffectCheckBox.y = 70;
         this.setCheckBox(this.hideSelfSkillEffectCheckBox,"隐藏自身忍术特效");
         this.hideSelfSkillEffectCheckBox.width = 182;
         addChild(this.hideSelfSkillEffectCheckBox);
         this.hideAllSkillEffectCheckBox = new MCheckBoxF();
         this.hideAllSkillEffectCheckBox.textColor = UIConfig.UI_WHITE;
         this.hideAllSkillEffectCheckBox.upTextColor = 16777215;
         this.hideAllSkillEffectCheckBox.x = this.hideSelfSkillEffectCheckBox.x;
         this.hideAllSkillEffectCheckBox.y = this.hideSelfSkillEffectCheckBox.y + 27;
         this.setCheckBox(this.hideAllSkillEffectCheckBox,"隐藏所有忍术特效");
         this.hideAllSkillEffectCheckBox.width = 182;
         addChild(this.hideAllSkillEffectCheckBox);
         this.hidePetTransformAppearanceCheckBox.x = this.hideSelfSkillEffectCheckBox.x;
         this.hidePetTransformAppearanceCheckBox.y = this.hideAllSkillEffectCheckBox.y + 27;
         this.splitEquipExtraTooltipCheckBox = new MCheckBoxF();
         this.splitEquipExtraTooltipCheckBox.textColor = UIConfig.UI_WHITE;
         this.splitEquipExtraTooltipCheckBox.upTextColor = 16777215;
         this.splitEquipExtraTooltipCheckBox.x = this.hideSelfSkillEffectCheckBox.x;
         this.splitEquipExtraTooltipCheckBox.y = 70;
         this.setCheckBox(this.splitEquipExtraTooltipCheckBox,"装备特性/神话属性分栏显示");
         this.splitEquipExtraTooltipCheckBox.width = 240;
         addChild(this.splitEquipExtraTooltipCheckBox);
         this.equipExtraTooltipThreeColumnsCheckBox = new MCheckBoxF();
         this.equipExtraTooltipThreeColumnsCheckBox.textColor = UIConfig.UI_WHITE;
         this.equipExtraTooltipThreeColumnsCheckBox.upTextColor = 16777215;
         this.equipExtraTooltipThreeColumnsCheckBox.x = this.splitEquipExtraTooltipCheckBox.x + 18;
         this.equipExtraTooltipThreeColumnsCheckBox.y = this.splitEquipExtraTooltipCheckBox.y + 25;
         this.setCheckBox(this.equipExtraTooltipThreeColumnsCheckBox,"改为3栏分栏");
         this.equipExtraTooltipThreeColumnsCheckBox.width = 190;
         addChild(this.equipExtraTooltipThreeColumnsCheckBox);
         this.equipExtraTooltipFourColumnsCheckBox = new MCheckBoxF();
         this.equipExtraTooltipFourColumnsCheckBox.textColor = UIConfig.UI_WHITE;
         this.equipExtraTooltipFourColumnsCheckBox.upTextColor = 16777215;
         this.equipExtraTooltipFourColumnsCheckBox.x = this.equipExtraTooltipThreeColumnsCheckBox.x;
         this.equipExtraTooltipFourColumnsCheckBox.y = this.equipExtraTooltipThreeColumnsCheckBox.y + 25;
         this.setCheckBox(this.equipExtraTooltipFourColumnsCheckBox,"改为4栏分栏");
         this.equipExtraTooltipFourColumnsCheckBox.width = 190;
         addChild(this.equipExtraTooltipFourColumnsCheckBox);
         this.hideSelfSkillEffectCheckBox.y = this.equipExtraTooltipFourColumnsCheckBox.y + 27;
         this.hideAllSkillEffectCheckBox.y = this.hideSelfSkillEffectCheckBox.y + 27;
         this.hidePetTransformAppearanceCheckBox.y = this.hideAllSkillEffectCheckBox.y + 27;
         this.bgmVolumeSlider = this.createVolumeSlider("背景音乐音量");
         this.bgmVolumeSlider.x = this.hideSelfSkillEffectCheckBox.x;
         this.bgmVolumeSlider.y = this.hidePetTransformAppearanceCheckBox.y + 31;
         addChild(this.bgmVolumeSlider);
         this.sfxVolumeSlider = this.createVolumeSlider("技能/界面音效音量");
         this.sfxVolumeSlider.x = this.hideSelfSkillEffectCheckBox.x;
         this.sfxVolumeSlider.y = this.bgmVolumeSlider.y + 43;
         addChild(this.sfxVolumeSlider);
         this._specialPageObjects = [this.hideSelfSkillEffectCheckBox,this.hideAllSkillEffectCheckBox,this.hidePetTransformAppearanceCheckBox,this.splitEquipExtraTooltipCheckBox,this.equipExtraTooltipThreeColumnsCheckBox,this.equipExtraTooltipFourColumnsCheckBox,this.bgmVolumeSlider,this.sfxVolumeSlider];
         this._mainPageObjects = [this.hideOtherCharPicCheckBox,this.hideOtherCharNameCheckBox,this.hideOtherSkillEffectCheckBox,this.hideZhenPingCheckBox,this.hideXinTiaoCheckBox,this.hideQuestTrackerWindowCheckBox,this.hideTroopHPPaneCheckBox,this.closeMapMusicCheckBox,this.closeActionMusicCheckBox,this.closeLingQiTeXiaoCheckBox,this.forbidWhisperCheckBox,this.forbidAddFriendCheckBox,this.forbidTradeInviteCheckBox,this.forbidFamilyInviteCheckBox,this.forbidTroopInviteCheckBox,this.closeCommitQuestCheckBox,this.hideOtherCharTipText,this._hideOtherCharBox,this.hideOtherCharNameTipText,this.hideOtherSkillEffectTipText,this.hideZhenPingTipText,this.hideXinTiaoTipText,this.closeMapMusicTipText,this.closeActionMusicTipText,this.forbidWhisperTipText,this.forbidAddFriendTipText,this.forbidTradeInviteTipText];
         this.specialSettingTabBtn.addEventListener(MouseEvent.CLICK,this.__clickSpecialTab,false,0,true);
         this.tabBtn1.addEventListener(MouseEvent.CLICK,this.__clickMainTab,false,0,true);
         this.hideSelfSkillEffectCheckBox.addEventListener(MouseEvent.CLICK,this.__hideSelfSkillEffect,false,0,true);
         this.hideAllSkillEffectCheckBox.addEventListener(MouseEvent.CLICK,this.__hideAllSkillEffect,false,0,true);
         this.splitEquipExtraTooltipCheckBox.addEventListener(MouseEvent.CLICK,this.__splitEquipExtraTooltip,false,0,true);
         this.equipExtraTooltipThreeColumnsCheckBox.addEventListener(MouseEvent.CLICK,this.__equipExtraTooltipThreeColumns,false,0,true);
         this.equipExtraTooltipFourColumnsCheckBox.addEventListener(MouseEvent.CLICK,this.__equipExtraTooltipFourColumns,false,0,true);
         this.bgmVolumeSlider.addEventListener(MouseEvent.MOUSE_DOWN,this.__startVolumeDrag,false,0,true);
         this.sfxVolumeSlider.addEventListener(MouseEvent.MOUSE_DOWN,this.__startVolumeDrag,false,0,true);
         this.showMainPage();
      }
      
      private function showMainPage() : void
      {
         this.toggleObjects(this._mainPageObjects,true);
         this.toggleObjects(this._specialPageObjects,false);
         this.tabBtn1.enabled = false;
         this.tabBtn2.enabled = true;
         this.specialSettingTabBtn.enabled = true;
      }
      
      private function showSpecialPage() : void
      {
         this.toggleObjects(this._mainPageObjects,false);
         this.toggleObjects(this._specialPageObjects,true);
         this.tabBtn1.enabled = true;
         this.tabBtn2.enabled = true;
         this.specialSettingTabBtn.enabled = false;
      }
      
      private function toggleObjects(param1:Array, param2:Boolean) : void
      {
         var _loc3_:int = 0;
         while(_loc3_ < param1.length)
         {
            if(param1[_loc3_])
            {
               param1[_loc3_].visible = param2;
            }
            _loc3_++;
         }
      }
      
      private function __clickMainTab(param1:MouseEvent) : void
      {
         this.showMainPage();
      }
      
      private function __clickSpecialTab(param1:MouseEvent) : void
      {
         this.hidePetTransformAppearanceCheckBox.selected = SysCfg.getInstance().hidePetTransformAppearance;
         this.splitEquipExtraTooltipCheckBox.selected = SysCfg.getInstance().splitEquipExtraTooltip;
         this.setVolumeSliderValue(this.bgmVolumeSlider,SysCfg.getInstance().bgmVolume);
         this.setVolumeSliderValue(this.sfxVolumeSlider,SysCfg.getInstance().sfxVolume);
         this.syncEquipExtraTooltipColumnCheckBoxes();
         this.showSpecialPage();
      }
      
      private function __splitEquipExtraTooltip(param1:MouseEvent = null) : void
      {
         SysCfg.getInstance().splitEquipExtraTooltip = this.splitEquipExtraTooltipCheckBox.selected;
         this.syncEquipExtraTooltipColumnCheckBoxes();
      }
      
      private function __equipExtraTooltipThreeColumns(param1:MouseEvent = null) : void
      {
         SysCfg.getInstance().equipExtraTooltipColumns = 3;
         this.syncEquipExtraTooltipColumnCheckBoxes();
      }
      
      private function __equipExtraTooltipFourColumns(param1:MouseEvent = null) : void
      {
         SysCfg.getInstance().equipExtraTooltipColumns = 4;
         this.syncEquipExtraTooltipColumnCheckBoxes();
      }
      
      private function createVolumeSlider(param1:String) : Sprite
      {
         var _loc2_:Sprite = new Sprite();
         var _loc3_:TextField = new TextField();
         var _loc4_:Sprite = new Sprite();
         _loc3_.name = "volumeLabel";
         _loc3_.mouseEnabled = false;
         _loc3_.textColor = 16777215;
         _loc3_.width = 180;
         _loc3_.height = 20;
         _loc3_.text = param1 + " 100%";
         _loc2_.addChild(_loc3_);
         _loc2_.graphics.beginFill(3355443,1);
         _loc2_.graphics.drawRect(0,22,170,6);
         _loc2_.graphics.endFill();
         _loc4_.name = "volumeKnob";
         _loc4_.graphics.beginFill(16763904,1);
         _loc4_.graphics.drawCircle(0,25,7);
         _loc4_.graphics.endFill();
         _loc2_.addChild(_loc4_);
         _loc2_.buttonMode = true;
         return _loc2_;
      }
      
      private function setVolumeSliderValue(param1:Sprite, param2:Number) : void
      {
         param2 = Math.max(0,Math.min(1,param2));
         var _loc3_:Sprite = param1.getChildByName("volumeKnob") as Sprite;
         var _loc4_:TextField = param1.getChildByName("volumeLabel") as TextField;
         if(_loc3_)
         {
            _loc3_.x = param2 * 170;
         }
         if(_loc4_)
         {
            _loc4_.text = (param1 == this.bgmVolumeSlider ? "背景音乐音量 " : "技能/界面音效音量 ") + Math.round(param2 * 100) + "%";
         }
      }
      
      private function __startVolumeDrag(param1:MouseEvent) : void
      {
         this.activeVolumeSlider = param1.currentTarget as Sprite;
         this.updateActiveVolumeSlider();
         addEventListener(Event.ENTER_FRAME,this.__previewVolumeDrag,false,0,true);
         if(stage)
         {
            stage.addEventListener(MouseEvent.MOUSE_MOVE,this.__dragVolume,false,0,true);
            stage.addEventListener(MouseEvent.MOUSE_UP,this.__stopVolumeDrag,false,0,true);
         }
      }
      
      private function __dragVolume(param1:MouseEvent) : void
      {
         this.updateActiveVolumeSlider();
         param1.updateAfterEvent();
      }
      
      private function __previewVolumeDrag(param1:Event) : void
      {
         this.updateActiveVolumeSlider();
      }
      
      private function __stopVolumeDrag(param1:MouseEvent) : void
      {
         var _loc2_:Sprite = this.activeVolumeSlider;
         var _loc3_:Number = 0;
         if(stage)
         {
            stage.removeEventListener(MouseEvent.MOUSE_MOVE,this.__dragVolume);
            stage.removeEventListener(MouseEvent.MOUSE_UP,this.__stopVolumeDrag);
         }
         removeEventListener(Event.ENTER_FRAME,this.__previewVolumeDrag);
         if(_loc2_)
         {
            _loc3_ = Math.max(0,Math.min(170,_loc2_.mouseX)) / 170;
            if(_loc2_ == this.bgmVolumeSlider)
            {
               SysCfg.getInstance().bgmVolume = _loc3_;
            }
            else
            {
               SysCfg.getInstance().sfxVolume = _loc3_;
            }
         }
         this.activeVolumeSlider = null;
      }
      
      private function updateActiveVolumeSlider() : void
      {
         if(!this.activeVolumeSlider)
         {
            return;
         }
         var _loc1_:Number = Math.max(0,Math.min(170,this.activeVolumeSlider.mouseX)) / 170;
         this.setVolumeSliderValue(this.activeVolumeSlider,_loc1_);
         if(this.activeVolumeSlider == this.bgmVolumeSlider)
         {
            SysCfg.getInstance().previewBgmVolume(_loc1_);
         }
         else
         {
            SysCfg.getInstance().previewSfxVolume(_loc1_);
         }
      }
      
      private function syncEquipExtraTooltipColumnCheckBoxes() : void
      {
         var _loc1_:Boolean = this.splitEquipExtraTooltipCheckBox.selected;
         var _loc2_:int = SysCfg.getInstance().equipExtraTooltipColumns;
         this.equipExtraTooltipThreeColumnsCheckBox.selected = _loc2_ == 3;
         this.equipExtraTooltipFourColumnsCheckBox.selected = _loc2_ != 3;
         this.equipExtraTooltipThreeColumnsCheckBox.enabled = _loc1_;
         this.equipExtraTooltipFourColumnsCheckBox.enabled = _loc1_;
         this.equipExtraTooltipThreeColumnsCheckBox.alpha = _loc1_ ? 1 : 0.5;
         this.equipExtraTooltipFourColumnsCheckBox.alpha = _loc1_ ? 1 : 0.5;
      }
      
      private function __hideSelfSkillEffect(param1:MouseEvent = null) : void
      {
         SysCfg.getInstance().hideSelfSkillEffect = this.hideSelfSkillEffectCheckBox.selected;
         this.syncSkillEffectCheckBoxes();
      }
      
      private function __hideAllSkillEffect(param1:MouseEvent = null) : void
      {
         var _loc2_:Boolean = this.hideAllSkillEffectCheckBox.selected;
         SysCfg.getInstance().hideSelfSkillEffect = _loc2_;
         SysCfg.getInstance().hideOthersSkillEffect = _loc2_;
         this.syncSkillEffectCheckBoxes();
      }
      
      private function syncSkillEffectCheckBoxes() : void
      {
         this.hideSelfSkillEffectCheckBox.selected = SysCfg.getInstance().hideSelfSkillEffect;
         this.hideAllSkillEffectCheckBox.selected = SysCfg.getInstance().hideSelfSkillEffect && SysCfg.getInstance().hideOthersSkillEffect;
         if(this.hideOtherSkillEffectCheckBox)
         {
            this.hideOtherSkillEffectCheckBox.selected = SysCfg.getInstance().hideOthersSkillEffect;
         }
      }
      
      override public function initWindow() : void
      {
         this.hideOtherCharPicCheckBox.selected = SysCfg.getInstance().hideCharAnimation;
         this.hideOtherCharNameCheckBox.selected = SysCfg.getInstance().hideCharName;
         this.hideOtherSkillEffectCheckBox.selected = SysCfg.getInstance().hideOthersSkillEffect;
         this.closeMapMusicCheckBox.selected = SysCfg.getInstance().forbidMapBackgoundMusic;
         this.closeActionMusicCheckBox.selected = SysCfg.getInstance().forbidActionVoice;
         this.closeLingQiTeXiaoCheckBox.selected = SysCfg.getInstance().isCloseLingQiTeXiao;
         this.hideTroopHPPaneCheckBox.selected = SysCfg.getInstance().hideTroopInfoPane;
         this.setShortcutKeyText(API.dataCenter.keyMap);
         this.hideZhenPingCheckBox.selected = SysCfg.getInstance().forbidEarthQuake;
         this.hideXinTiaoCheckBox.selected = SysCfg.getInstance().forbidHeartBreak;
         this.hideQuestTrackerWindowCheckBox.selected = SysCfg.getInstance().hideQuestTrackPane;
         this.hideTroopHPPaneCheckBox.selected = SysCfg.getInstance().hideTroopInfoPane;
         this.forbidWhisperCheckBox.selected = SysCfg.getInstance().forbidSiLiao;
         this.forbidAddFriendCheckBox.selected = SysCfg.getInstance().forbidFriendInvite;
         this.forbidTradeInviteCheckBox.selected = SysCfg.getInstance().forbidTradeInvite;
         this.forbidFamilyInviteCheckBox.selected = SysCfg.getInstance().forbidBanghuiInvite;
         this.forbidTroopInviteCheckBox.selected = SysCfg.getInstance().forbidTroopInvite;
         this.closeCommitQuestCheckBox.selected = SysCfg.getInstance().closeCommitQuest;
         this.hideSelfSkillEffectCheckBox.selected = SysCfg.getInstance().hideSelfSkillEffect;
         this.hideAllSkillEffectCheckBox.selected = SysCfg.getInstance().hideSelfSkillEffect && SysCfg.getInstance().hideOthersSkillEffect;
         this.splitEquipExtraTooltipCheckBox.selected = SysCfg.getInstance().splitEquipExtraTooltip;
         this.syncEquipExtraTooltipColumnCheckBoxes();
         this.showMainPage();
      }
      
      private function __forbidFamilyInvite(param1:MouseEvent) : void
      {
         SysCfg.getInstance().forbidBanghuiInvite = this.forbidFamilyInviteCheckBox.selected;
      }
      
      private function setCheckBox(param1:MCheckBox, param2:String) : void
      {
         param1.text = param2;
         param1.width = 186;
         param1.isScale9Grid = false;
      }
      
      private function __hideOtherChar(param1:MouseEvent = null) : void
      {
         SysCfg.getInstance().hideCharAnimation = this.hideOtherCharPicCheckBox.selected;
      }
      
      private function __hideXinTiao(param1:MouseEvent) : void
      {
         SysCfg.getInstance().forbidHeartBreak = this.hideXinTiaoCheckBox.selected;
      }
      
      private function setText() : void
      {
         var box:Box;
         this.tabBtn1.text = CN.SYSTEM_CONFIG;
         this.tabBtn2.text = CN.SYSTEM_CONFIG_SHORTCUT_KEY_SET_BTN;
         this.tabBtn1.width = 59;
         this.tabBtn2.width = 59;
         this.tabBtn1.isScale9Grid = this.tabBtn2.isScale9Grid = false;
         this.tabBtn2.x = this.tabBtn1.x + this.tabBtn1.width + 1;
         this.tabBtn1.enabled = false;
         this.setCheckBox(this.hideOtherCharPicCheckBox,CN.SYSTEM_CONFIG_HIDE_OTHER_CHAR_PIC);
         this.setCheckBox(this.hideOtherCharNameCheckBox,CN.SYSTEM_CONFIG_HIDE_OTHER_CHAR_NAME);
         this.setCheckBox(this.hideOtherSkillEffectCheckBox,CN.SYSTEM_CONFIG_HIDE_OTHER_MO_FA_TEXIAO);
         this.setCheckBox(this.hideZhenPingCheckBox,CN.SYSTEM_CONFIG_HIDE_ZHEN_PING);
         this.setCheckBox(this.hideXinTiaoCheckBox,CN.SYSTEM_CONFIG_HIDE_XIN_TIAO);
         this.setCheckBox(this.hideQuestTrackerWindowCheckBox,CN.SYSTEM_CONFIG_HIDE_QUEST_TRACKER_WINDOW);
         this.setCheckBox(this.hideTroopHPPaneCheckBox,CN.SYSTEM_CONFIG_HIDE_TROOP_HP_PANE);
         this.setCheckBox(this.closeMapMusicCheckBox,CN.SYSTEM_CONFIG_CLOSE_MAP_MUSIC);
         this.setCheckBox(this.closeActionMusicCheckBox,CN.SYSTEM_CONFIG_CLOSE_ACTION_MUSIC);
         this.setCheckBox(this.closeLingQiTeXiaoCheckBox,CN.SYSTEM_CONFIG_CLOSE_LingQi_TeXiao);
         this.setCheckBox(this.forbidWhisperCheckBox,CN.SYSTEM_CONFIG_FORBID_WHISPER);
         this.setCheckBox(this.forbidAddFriendCheckBox,CN.SYSTEM_CONFIG_FORBID_ADD_FRIEND);
         this.setCheckBox(this.forbidTradeInviteCheckBox,CN.SYSTEM_CONFIG_FORBID_TRADE_INVITE);
         this.setCheckBox(this.forbidFamilyInviteCheckBox,CN.SYSTEM_CONFIG_FORBID_FAMILY_INVITE);
         this.setCheckBox(this.forbidTroopInviteCheckBox,CN.SYSTEM_CONFIG_FORBID_TROOP_INVITE);
         this.setCheckBox(this.closeCommitQuestCheckBox,LangUtil.get("SYSCONFIG_CLOSE_COMMIT_QUEST"));
         this.setCheckBox(this.hidePetTransformAppearanceCheckBox,"隐藏宠物变身卡外观");
         this.hideOtherCharTipText = BaseUtil.getLabel("",16773120);
         addChild(this.hideOtherCharTipText);
         with(this.hideOtherCharTipText)
         {
            width = 170;
            adjustContent = false;
            x = 40;
            y = 94;
            text = CN.SYSTEM_CONFIG_SHORTCUT_KEY;
         }
         box = new Box();
         this._hideOtherCharBox = box;
         addChild(box);
         box.setSize(163,44);
         box.x = 27;
         box.y = 114;
         this.hideOtherCharTipText1 = new TextField();
         box.addContentChild(this.hideOtherCharTipText1);
         with(this.hideOtherCharTipText1)
         {
            mouseEnabled = false;
            textColor = 65280;
            width = 163;
            multiline = true;
            htmlText = CN.SYSTEM_CONFIG_HIDE_OTHER_CHAR_PIC_TIP;
            height = textHeight + 6;
         }
         this.hideOtherCharNameTipText = BaseUtil.getLabel("",16773120);
         addChild(this.hideOtherCharNameTipText);
         with(this.hideOtherCharNameTipText)
         {
            width = 170;
            adjustContent = false;
            x = 40;
            y = 188;
            text = CN.SYSTEM_CONFIG_SHORTCUT_KEY;
         }
         this.hideOtherSkillEffectTipText = BaseUtil.getLabel("",16773120);
         addChild(this.hideOtherSkillEffectTipText);
         with(this.hideOtherSkillEffectTipText)
         {
            width = 170;
            adjustContent = false;
            x = 40;
            y = 235;
            text = CN.SYSTEM_CONFIG_HIDE_OTHER_MO_FA_TEXIAO_TIP;
         }
         this.hideZhenPingTipText = BaseUtil.getLabel("",16773120);
         addChild(this.hideZhenPingTipText);
         with(this.hideZhenPingTipText)
         {
            width = 170;
            adjustContent = false;
            x = 40;
            y = 282;
            text = CN.SYSTEM_CONFIG_HIDE_ZHEN_PING_TIP;
         }
         this.hideXinTiaoTipText = BaseUtil.getLabel("",16773120);
         addChild(this.hideXinTiaoTipText);
         with(this.hideXinTiaoTipText)
         {
            width = 170;
            adjustContent = false;
            x = 40;
            y = 329;
            text = CN.SYSTEM_CONFIG_HIDE_XIN_TIAO_TIP;
         }
         this.closeMapMusicTipText = BaseUtil.getLabel("",16773120);
         addChild(this.closeMapMusicTipText);
         with(this.closeMapMusicTipText)
         {
            width = 170;
            adjustContent = false;
            x = 242;
            y = 94;
            text = CN.SYSTEM_CONFIG_SHORTCUT_KEY_SWITCH;
         }
         this.closeActionMusicTipText = BaseUtil.getLabel("",16773120);
         addChild(this.closeActionMusicTipText);
         with(this.closeActionMusicTipText)
         {
            width = 170;
            adjustContent = false;
            x = 242;
            y = 142;
            text = CN.SYSTEM_CONFIG_SHORTCUT_KEY_SWITCH.substr(0,6) + "Ctrl + Y";
         }
         this.forbidWhisperTipText = BaseUtil.getLabel("",16773120);
         addChild(this.forbidWhisperTipText);
         with(this.forbidWhisperTipText)
         {
            width = 170;
            adjustContent = false;
            x = 242;
            y = 189;
            text = CN.SYSTEM_CONFIG_FORBID_WHISPER_TIP;
         }
         this.forbidAddFriendTipText = BaseUtil.getLabel("",16773120);
         addChild(this.forbidAddFriendTipText);
         with(this.forbidAddFriendTipText)
         {
            width = 170;
            adjustContent = false;
            x = 242;
            y = 235;
            text = CN.SYSTEM_CONFIG_FORBID_ADD_FRIEND_TIP;
         }
         this.forbidTradeInviteTipText = BaseUtil.getLabel("",16773120);
         addChild(this.forbidTradeInviteTipText);
         with(this.forbidTradeInviteTipText)
         {
            width = 170;
            adjustContent = false;
            x = 242;
            y = 282;
            text = CN.SYSTEM_CONFIG_FORBID_TRADE_INVITE_TIP;
         }
      }
      
      private function __clickCloseCommitQuestChenkBoxHandler(param1:MouseEvent) : void
      {
         SysCfg.getInstance().closeCommitQuest = this.closeCommitQuestCheckBox.selected;
      }
      
      private function __hidePetTransformAppearance(param1:MouseEvent = null) : void
      {
         SysCfg.getInstance().hidePetTransformAppearance = this.hidePetTransformAppearanceCheckBox.selected;
      }
      
      private function __hideOtherCharName(param1:MouseEvent = null) : void
      {
         SysCfg.getInstance().hideCharName = this.hideOtherCharNameCheckBox.selected;
      }
      
      private function setEventListener() : void
      {
         this.hideOtherCharPicCheckBox.addEventListener(MouseEvent.CLICK,this.__hideOtherChar,false,0,true);
         this.hideOtherCharNameCheckBox.addEventListener(MouseEvent.CLICK,this.__hideOtherCharName,false,0,true);
         this.hideOtherSkillEffectCheckBox.addEventListener(MouseEvent.CLICK,this.__hideOtherMoFaTeXiao,false,0,true);
         this.hideZhenPingCheckBox.addEventListener(MouseEvent.CLICK,this.__hideZhenPing,false,0,true);
         this.hideXinTiaoCheckBox.addEventListener(MouseEvent.CLICK,this.__hideXinTiao,false,0,true);
         this.hideQuestTrackerWindowCheckBox.addEventListener(MouseEvent.CLICK,this.__hideQuestTrackerWindow,false,0,true);
         this.hideTroopHPPaneCheckBox.addEventListener(MouseEvent.CLICK,this.__hideTroopHPPane,false,0,true);
         this.closeMapMusicCheckBox.addEventListener(MouseEvent.CLICK,this.__closeMapMusic,false,0,true);
         this.closeActionMusicCheckBox.addEventListener(MouseEvent.CLICK,this.__closeActionMusic,false,0,true);
         this.closeLingQiTeXiaoCheckBox.addEventListener(MouseEvent.CLICK,this.__closeLingQiTeXiao,false,0,true);
         this.forbidWhisperCheckBox.addEventListener(MouseEvent.CLICK,this.__forbidWhisper,false,0,true);
         this.forbidAddFriendCheckBox.addEventListener(MouseEvent.CLICK,this.__forbidAddFriend,false,0,true);
         this.forbidTradeInviteCheckBox.addEventListener(MouseEvent.CLICK,this.__forbidTradeInvite,false,0,true);
         this.forbidFamilyInviteCheckBox.addEventListener(MouseEvent.CLICK,this.__forbidFamilyInvite,false,0,true);
         this.forbidTroopInviteCheckBox.addEventListener(MouseEvent.CLICK,this.__forbidTroopInvite,false,0,true);
         this.tabBtn2.addEventListener(MouseEvent.CLICK,this.__setKeyboarWindowVisible,false,0,true);
      }
      
      public function setHideXinTiao() : void
      {
         this.hideXinTiaoCheckBox.selected = !this.hideXinTiaoCheckBox.selected;
         SysCfg.getInstance().forbidHeartBreak = this.hideXinTiaoCheckBox.selected;
      }
      
      private function __hideZhenPing(param1:MouseEvent) : void
      {
         SysCfg.getInstance().forbidEarthQuake = this.hideZhenPingCheckBox.selected;
      }
      
      private function __forbidAddFriend(param1:MouseEvent) : void
      {
         SysCfg.getInstance().forbidFriendInvite = this.forbidAddFriendCheckBox.selected;
      }
      
      public function setHideQuestTrackerWindowCheckBox(param1:Boolean) : void
      {
         this.hideQuestTrackerWindowCheckBox.selected = param1;
      }
      
      public function setHidePetTransformAppearanceCheckBox(param1:Boolean) : void
      {
         this.hidePetTransformAppearanceCheckBox.selected = param1;
      }
      
      public function setShortcutKeyText(param1:Dictionary) : void
      {
         var _loc2_:Object = null;
         var _loc3_:String = null;
         for(_loc2_ in param1)
         {
            if(_loc2_ != 0 && Boolean(param1[_loc2_]))
            {
               _loc3_ = "";
               switch(param1[_loc2_].action)
               {
                  case KeyDef.KEY_ID_6:
                     _loc3_ = CN.SYSTEM_CONFIG_SHORTCUT_KEY.substr(0,6) + KeyUtil.getKeyboardCellValue(int(_loc2_)).name;
                     this.hideOtherCharTipText.text = _loc3_;
                     break;
                  case KeyDef.KEY_ID_7:
                     _loc3_ = CN.SYSTEM_CONFIG_SHORTCUT_KEY.substr(0,6) + KeyUtil.getKeyboardCellValue(int(_loc2_)).name;
                     this.hideOtherCharNameTipText.text = _loc3_;
                     break;
                  case KeyDef.KEY_ID_10:
                     _loc3_ = CN.SYSTEM_CONFIG_SHORTCUT_KEY_SWITCH.substr(0,6) + KeyUtil.getKeyboardCellValue(int(_loc2_)).name;
                     this.closeMapMusicTipText.text = _loc3_;
               }
            }
         }
      }
      
      private function __hideQuestTrackerWindow(param1:MouseEvent) : void
      {
         SysCfg.getInstance().hideQuestTrackPane = this.hideQuestTrackerWindowCheckBox.selected;
         if(API.ui.content.questWindow)
         {
            API.ui.content.questWindow.setTrackBtnState(!this.hideQuestTrackerWindowCheckBox.selected);
         }
      }
      
      private function __hideOtherMoFaTeXiao(param1:MouseEvent = null) : void
      {
         SysCfg.getInstance().hideOthersSkillEffect = this.hideOtherSkillEffectCheckBox.selected;
      }
      
      private function __hideTroopHPPane(param1:MouseEvent = null) : void
      {
         SysCfg.getInstance().hideTroopInfoPane = this.hideTroopHPPaneCheckBox.selected;
      }
      
      private function __closeMapMusic(param1:MouseEvent = null) : void
      {
         SysCfg.getInstance().forbidMapBackgoundMusic = this.closeMapMusicCheckBox.selected;
      }
      
      public function setHideZhenPing() : void
      {
         this.hideZhenPingCheckBox.selected = !this.hideZhenPingCheckBox.selected;
         SysCfg.getInstance().forbidEarthQuake = this.hideZhenPingCheckBox.selected;
      }
      
      private function __closeActionMusic(param1:MouseEvent = null) : void
      {
         SysCfg.getInstance().forbidActionVoice = this.closeActionMusicCheckBox.selected;
      }
      
      private function setStyle() : void
      {
         this.hideOtherCharPicCheckBox.upTextColor = this.hideOtherCharNameCheckBox.upTextColor = this.hideOtherSkillEffectCheckBox.upTextColor = this.hideZhenPingCheckBox.upTextColor = this.hideXinTiaoCheckBox.upTextColor = this.hideQuestTrackerWindowCheckBox.upTextColor = this.hideTroopHPPaneCheckBox.upTextColor = this.closeMapMusicCheckBox.upTextColor = this.closeActionMusicCheckBox.upTextColor = this.closeLingQiTeXiaoCheckBox.upTextColor = this.forbidWhisperCheckBox.upTextColor = this.forbidAddFriendCheckBox.upTextColor = this.forbidTradeInviteCheckBox.upTextColor = this.forbidFamilyInviteCheckBox.upTextColor = this.forbidTroopInviteCheckBox.upTextColor = this.closeCommitQuestCheckBox.upTextColor = this.hidePetTransformAppearanceCheckBox.upTextColor = 16777215;
         this.hideOtherCharPicCheckBox.width = this.hideOtherCharNameCheckBox.width = this.hideOtherSkillEffectCheckBox.width = this.hideZhenPingCheckBox.width = this.hideXinTiaoCheckBox.width = this.hideQuestTrackerWindowCheckBox.width = this.hideTroopHPPaneCheckBox.width = this.closeMapMusicCheckBox.width = this.closeActionMusicCheckBox.width = this.closeLingQiTeXiaoCheckBox.width = this.forbidWhisperCheckBox.width = this.forbidAddFriendCheckBox.width = this.forbidTradeInviteCheckBox.width = this.forbidFamilyInviteCheckBox.width = this.forbidTroopInviteCheckBox.width = this.closeCommitQuestCheckBox.width = this.hidePetTransformAppearanceCheckBox.width = 182;
      }
      
      private function __forbidWhisper(param1:MouseEvent) : void
      {
         SysCfg.getInstance().forbidSiLiao = this.forbidWhisperCheckBox.selected;
      }
      
      private function __closeLingQiTeXiao(param1:MouseEvent = null) : void
      {
         SysCfg.getInstance().isCloseLingQiTeXiao = this.closeLingQiTeXiaoCheckBox.selected;
      }
      
      private function __forbidTradeInvite(param1:MouseEvent) : void
      {
         SysCfg.getInstance().forbidTradeInvite = this.forbidTradeInviteCheckBox.selected;
      }
      
      private function __forbidTroopInvite(param1:MouseEvent) : void
      {
         SysCfg.getInstance().forbidTroopInvite = this.forbidTroopInviteCheckBox.selected;
      }
   }
}

