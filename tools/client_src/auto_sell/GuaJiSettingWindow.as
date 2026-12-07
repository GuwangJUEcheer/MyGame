package com.mxw.uifl.controls.guaji
{
   import com.mxw.common.API;
   import com.mxw.common.data.CharacterConfig;
   import com.mxw.common.data.GuaJiSettingInfoData;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.storage.LocalStorageInternal;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.LangUtilUI;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCheckBox;
   import com.mxw.uifl.base.controls.MComboBox;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MTextInput2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.controls.component.LeafBorder;
   import com.mxw.uifl.controls.vip.VIPManager;
   import com.mxw.uifl.events.GuaJiEvent;
   import fl.data.DataProvider;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class GuaJiSettingWindow extends UIWindow
   {
      
      private var _autoSkillLabel1:MLabel;
      
      private var _collectCheckLabel1:MLabel;
      
      private var _levelComboBox:MComboBox;
      
      private var _battleRangeLabel1:MLabel;
      
      private var _mpCheckBox:MCheckBox;
      
      private var _collectSettingBg:LeafBorder;
      
      private var _epCheckBox:MCheckBox;
      
      private var _battleTimeLabel:MLabel;
      
      private var _skillCheckBox:MCheckBox;
      
      private var _autoChongwuSkillLabel:MLabel;
      
      private var _collectCheckLabel:MLabel;
      
      private var _zhangXianShuCheckBox:MCheckBox;
      
      private var _professionComboBox:MComboBox;
      
      private var _hpComboBox:MComboBox;
      
      private var _autoSkillCheckBox:MCheckBox;
      
      private var _autoUpgradeSkillCheckBox:MCheckBox;
      
      private var _battleTimeLabel1:MLabel;
      
      private var _promptLabel:MLabel;
      
      private var _rangeInput:MTextInput2;
      
      private var _hpLabel1:MLabel;
      
      private var _hpLabel2:MLabel;
      
      private var _shouHuCheckBox:MCheckBox;
      
      private var _clOthersCheckBox:MCheckBox;
      
      private var _autoSkillLabel:MLabel;
      
      private var _clMoneyCheckBox:MCheckBox;
      
      private var _autoSellCheckBox:MCheckBox;
      
      private var _autoSellSettingBg:LeafBorder;
      
      private var _autoSellEnabledCheckBox:MCheckBox;
      
      private var _autoSellLevelComboBox:MComboBox;
      
      private var _autoSellJobComboBox:MComboBox;
      
      private var _autoSellQualityComboBox:MComboBox;
      
      private var _autoSellIngredientsCheckBox:MCheckBox;
      
      private var _autoSellFragmentsCheckBox:MCheckBox;
      
      private var _autoSellBooksCheckBox:MCheckBox;
      
      private var _autoSellHintLabel:MLabel;
      
      private var _autoSellStrengthComboBox:MComboBox;
      
      private var _settingInfo:GuaJiSettingInfoData;
      
      private var _hpInput:MTextInput2;
      
      private var _hpCheckBox:MCheckBox;
      
      private var _clCaiLiaoCheckBox:MCheckBox;
      
      private var _isInit:Boolean;
      
      private var _cwSkillComboBox:MComboBox;
      
      private var _clQuestCheckBox:MCheckBox;
      
      private var _timeInput:MTextInput2;
      
      private var _zaiShengCheckBox:MCheckBox;
      
      private var _clDrugCheckBox:MCheckBox;
      
      private var _hpLabel:MLabel;
      
      private var _zhenqiCheckBox:MCheckBox;
      
      private var _qulityComboBox:MComboBox;
      
      private var _daZuoCheckBox:MCheckBox;
      
      private var _battleSettingBg:LeafBorder;
      
      private var _mpLabel1:MLabel;
      
      private var _mpLabel2:MLabel;
      
      private var _mpInput:MTextInput2;
      
      private var _collectCheckBox:MCheckBox;
      
      private var _replyCheckBox:MCheckBox;
      
      private var _unlimitedTimeCheckBox:MCheckBox;
      
      private var _stopBtn:MButton3;
      
      private var _mpComboBox:MComboBox;
      
      private var _cwSkillCheckBox:MCheckBox;
      
      private var _avoidBossCheckBox:MCheckBox;
      
      private var _skillComboBox:MComboBox;
      
      private var _mpLabel:MLabel;
      
      private var _autoChongwuSkillLabel1:MLabel;
      
      private var _eatDrugSettingBg:LeafBorder;
      
      private var _cwEpCheckBox:MCheckBox;
      
      private var _battleRangeLabel:MLabel;
      
      private var _startBtn:MButton3;
      
      public function GuaJiSettingWindow()
      {
         super(664,492,true);
         title = CN.GUAJI_SETTING_WINDOW_TITLE;
         addEventListener(Event.ADDED_TO_STAGE,this.addToStageHandler,false,0,true);
         addEventListener(Event.ADDED_TO_STAGE,this.removeStageHandler,false,0,true);
      }
      
      private function createTextInput(param1:Number, param2:Number, param3:int = 100) : MTextInput2
      {
         var input:MTextInput2 = null;
         var px:Number = param1;
         var py:Number = param2;
         var maxValue:int = param3;
         input = new MTextInput2();
         input.x = px;
         input.y = py;
         input.textField.restrict = "0-9";
         input.color = 16777215;
         input.align = "center";
         input.width = 40;
         input.enableInput = true;
         addChild(input);
         input.textField.addEventListener(Event.CHANGE,function():void
         {
            if(int(input.text) > maxValue)
            {
               input.text = maxValue + "";
            }
         });
         return input;
      }
      
      private function updateView() : void
      {
         this._hpCheckBox.selected = this._settingInfo.autoReplyHp;
         this._mpCheckBox.selected = this._settingInfo.autoReplyMp;
         this._hpComboBox.selectedIndex = this._settingInfo.auotReplyHpType;
         this._hpInput.text = this._settingInfo.auotReplyHpValue + "";
         this._mpComboBox.selectedIndex = this._settingInfo.auotReplyMpType;
         this._mpInput.text = this._settingInfo.auotReplyMpValue + "";
         this._epCheckBox.selected = this._settingInfo.autoUseEpDrug;
         this._zhenqiCheckBox.selected = this._settingInfo.autoUseZhenQiDrug;
         this._cwEpCheckBox.selected = this._settingInfo.autoUseChongWuEpDrug;
         this._collectCheckBox.selected = this._settingInfo.autoCollect;
         this._professionComboBox.selectedIndex = this._settingInfo.collectProfession;
         this._levelComboBox.selectedIndex = this._settingInfo.collectLevelType;
         this._qulityComboBox.selectedIndex = this._settingInfo.collectQuality;
         this._clQuestCheckBox.selected = this._settingInfo.isCollectQuestion;
         this._clDrugCheckBox.selected = this._settingInfo.isCollectDrug;
         this._clMoneyCheckBox.selected = this._settingInfo.isCollectMoney;
         this._autoSellCheckBox.selected = this._settingInfo.autoSellPickedEquip;
         this._clCaiLiaoCheckBox.selected = this._settingInfo.isCollectCaiLiao;
         this._clOthersCheckBox.selected = this._settingInfo.isCollectOthers;
         this._autoSellEnabledCheckBox.selected = this._settingInfo.autoSellEnabled;
         this._autoSellLevelComboBox.selectedIndex = this.getAutoSellLevelIndex(this._settingInfo.autoSellMaxLevel);
         this._autoSellJobComboBox.selectedIndex = this._settingInfo.autoSellJobIndex;
         this._autoSellQualityComboBox.selectedIndex = this._settingInfo.autoSellMaxQuality;
         this._autoSellIngredientsCheckBox.selected = this._settingInfo.autoSellIngredients;
         this._autoSellFragmentsCheckBox.selected = this._settingInfo.autoSellFragments;
         this._autoSellBooksCheckBox.selected = this._settingInfo.autoSellBooks;
         this._skillComboBox.selectedIndex = this._settingInfo.autoSkillType;
         this._cwSkillComboBox.selectedIndex = this._settingInfo.autoChongWuSkillType;
         this._skillCheckBox.selected = this._settingInfo.autoWulinEffect;
         this._cwSkillCheckBox.selected = this._settingInfo.autoZhanYiEffect;
         this._zhangXianShuCheckBox.selected = this._settingInfo.autoZhangXian;
         this._zaiShengCheckBox.selected = this._settingInfo.autoZaiSheng;
         this._shouHuCheckBox.selected = this._settingInfo.autoShouhu;
         this._autoUpgradeSkillCheckBox.selected = this._settingInfo.autoUpgradeSkill;
         this._rangeInput.text = this._settingInfo.autoBattleRange + "";
         if(!this._settingInfo.autoBattleTime)
         {
            this._settingInfo.autoBattleTime = 0;
         }
         this._timeInput.text = this._settingInfo.autoBattleTime + "";
         this._unlimitedTimeCheckBox.selected = this._settingInfo.unlimitedAutoBattleTime;
         this._daZuoCheckBox.selected = this._settingInfo.autoDaZuo;
         this._avoidBossCheckBox.selected = this._settingInfo.autoAvoidBoss;
         this._replyCheckBox.selected = this._settingInfo.autoReply;
         API.ui.content.charactorInfoPane.setReplyMpAndHp(this._settingInfo.auotReplyHpValue,this._settingInfo.auotReplyMpValue);
         this.updateAutoSellVipState();
         this.updateTimeInputState();
         this.clickCheckBoxHandler(null);
      }
      
      private function autoSkillHandler(param1:MouseEvent) : void
      {
         this._skillCheckBox.selected = this._zhangXianShuCheckBox.selected = this._zaiShengCheckBox.selected = this._shouHuCheckBox.selected = this._cwSkillCheckBox.selected = this._autoSkillCheckBox.selected;
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         this._eatDrugSettingBg = new LeafBorder(40);
         this._eatDrugSettingBg.width = 352;
         this._eatDrugSettingBg.height = 153;
         this._eatDrugSettingBg.x = _contentBg.x + UIConfig.BORDER_GAP;
         this._eatDrugSettingBg.y = _contentBg.y + UIConfig.BORDER_GAP + 24;
         addChild(this._eatDrugSettingBg);
         this._eatDrugSettingBg.labelText = LangUtilUI.get("UI_11");
         this._collectSettingBg = new LeafBorder(40);
         this._collectSettingBg.width = 352;
         this._collectSettingBg.height = 86;
         this._collectSettingBg.x = this._eatDrugSettingBg.x;
         this._collectSettingBg.y = this._eatDrugSettingBg.y + this._eatDrugSettingBg.height + 24;
         addChild(this._collectSettingBg);
         this._collectSettingBg.labelText = LangUtilUI.get("UI_70");
         this._battleSettingBg = new LeafBorder(40);
         this._battleSettingBg.width = _contentBg.width - this._eatDrugSettingBg.width - UIConfig.BORDER_GAP * 3;
         this._battleSettingBg.height = this._collectSettingBg.height + this._eatDrugSettingBg.height + 24;
         this._battleSettingBg.x = this._eatDrugSettingBg.x + this._eatDrugSettingBg.width + UIConfig.BORDER_GAP;
         this._battleSettingBg.y = this._eatDrugSettingBg.y;
         addChild(this._battleSettingBg);
         this._battleSettingBg.labelText = LangUtilUI.get("UI_71");
         this._hpCheckBox = this.createCheckBox(this._eatDrugSettingBg.x + UIConfig.CONTENT_GAP,this._eatDrugSettingBg.y + UIConfig.CONTENT_GAP," ");
         this._hpLabel = this.createLabel(this._hpCheckBox.x + 25,this._hpCheckBox.y,CN.GUAJI_AUTO_REPLY_HP_LABEL,76);
         this._hpInput = this.createTextInput(this._hpLabel.x + 80,this._hpCheckBox.y);
         this._hpLabel1 = this.createLabel(this._hpInput.x + this._hpInput.width,this._hpLabel.y,LangUtil.get("GUAJI_AUTO_REPLY_HP_LABEL_2"),64);
         this._hpLabel1.align = "center";
         this._hpComboBox = this.createComboBox(this._hpInput.x + 105,this._hpCheckBox.y,CN.GUAJI_DRUG_COMBOX_STRS);
         this._hpLabel2 = this.createLabel(this._hpComboBox.x + this._hpComboBox.width,this._hpLabel.y,LangUtil.get("GUAJI_AUTO_REPLY_HP_LABEL_3"),50);
         this._mpCheckBox = this.createCheckBox(this._hpCheckBox.x,this._hpCheckBox.y + this._hpCheckBox.height + UIConfig.BORDER_GAP," ");
         this._mpLabel = this.createLabel(this._mpCheckBox.x + 25,this._mpCheckBox.y,CN.GUAJI_AUTO_REPLY_MP_LABEL,76);
         this._mpInput = this.createTextInput(this._mpLabel.x + 80,this._mpCheckBox.y);
         this._mpLabel1 = this.createLabel(this._mpInput.x + this._mpInput.width,this._mpLabel.y,LangUtil.get("GUAJI_AUTO_REPLY_HP_LABEL_2"),64);
         this._mpLabel1.align = "center";
         this._mpComboBox = this.createComboBox(this._mpInput.x + 105,this._mpCheckBox.y,CN.GUAJI_DRUG_COMBOX_STRS);
         this._mpLabel2 = this.createLabel(this._mpComboBox.x + this._mpComboBox.width,this._mpLabel.y,LangUtil.get("GUAJI_AUTO_REPLY_HP_LABEL_3"),50);
         this._epCheckBox = this.createCheckBox(this._hpCheckBox.x,this._mpCheckBox.y + this._mpCheckBox.height + 20,CN.GUAJI_AUTO_USE_EP_LABEL,15459201,340);
         this._zhenqiCheckBox = this.createCheckBox(this._hpCheckBox.x,this._epCheckBox.y + this._epCheckBox.height + UIConfig.BORDER_GAP,CN.GUAJI_AUTO_USE_ZHENQI_LABEL,15459201,340);
         this._cwEpCheckBox = this.createCheckBox(this._hpCheckBox.x,this._zhenqiCheckBox.y + this._zhenqiCheckBox.height + UIConfig.BORDER_GAP,CN.GUAJI_CHONGQU_AUTO_USE_EP_LABEL,15459201,340);
         this._collectCheckBox = this.createCheckBox(this._hpCheckBox.x,this._collectSettingBg.y + UIConfig.CONTENT_GAP," ");
         this._collectCheckLabel = this.createLabel(this._hpCheckBox.x + 25,this._collectCheckBox.y,CN.GUAJI_COLLECT_LABEL,32);
         this._professionComboBox = this.createComboBox(this._collectCheckLabel.x + 30,this._collectCheckBox.y,CN.GUAJI_PROFESSION_COMBOX_STRS);
         this._levelComboBox = this.createComboBox(this._professionComboBox.x + this._professionComboBox.width,this._collectCheckBox.y,CN.GUAJI_LEVEL_COMBOX_STRS);
         this._qulityComboBox = this.createComboBox(this._levelComboBox.x + this._levelComboBox.width,this._collectCheckBox.y,CN.GUAJI_QULITY_COMBOX_STRS);
         this._collectCheckLabel1 = this.createLabel(this._qulityComboBox.x + this._qulityComboBox.width,this._collectCheckLabel.y,LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_6_2"),32);
         this._clQuestCheckBox = this.createCheckBox(this._hpCheckBox.x,this._collectCheckBox.y + this._collectCheckBox.height + UIConfig.BORDER_GAP,CN.GUAJI_COLLECT_GOODS_LABELS[0],2003199,120);
         this._clDrugCheckBox = this.createCheckBox(this._hpCheckBox.x + 120,this._clQuestCheckBox.y,CN.GUAJI_COLLECT_GOODS_LABELS[1],2003199,120);
         this._clMoneyCheckBox = this.createCheckBox(this._clDrugCheckBox.x + 120,this._clQuestCheckBox.y,CN.GUAJI_COLLECT_GOODS_LABELS[2],2003199,100);
         this._clCaiLiaoCheckBox = this.createCheckBox(this._hpCheckBox.x,this._clQuestCheckBox.y + this._clQuestCheckBox.height + UIConfig.BORDER_GAP,CN.GUAJI_COLLECT_GOODS_LABELS[3],2003199,120);
         this._clOthersCheckBox = this.createCheckBox(this._clDrugCheckBox.x,this._clCaiLiaoCheckBox.y,CN.GUAJI_COLLECT_GOODS_LABELS[4],2003199,120);
         this._autoSellCheckBox = this.createCheckBox(this._clMoneyCheckBox.x - 12,this._clCaiLiaoCheckBox.y,LangUtil.get("GUAJI_AUTO_SELL_PICKED_EQUIP"),2003199,128);
         this._autoSellCheckBox.addEventListener(MouseEvent.CLICK,this.autoSellClickHandler,false,0,true);
         this._autoSellSettingBg = new LeafBorder(40);
         this._autoSellSettingBg.width = _contentBg.width - UIConfig.BORDER_GAP * 2;
         this._autoSellSettingBg.height = 104;
         this._autoSellSettingBg.x = this._eatDrugSettingBg.x;
         this._autoSellSettingBg.y = this._collectSettingBg.y + this._collectSettingBg.height + 18;
         addChild(this._autoSellSettingBg);
         this._autoSellSettingBg.labelText = "自动出售";
         this._autoSellEnabledCheckBox = this.createCheckBox(this._autoSellSettingBg.x + UIConfig.CONTENT_GAP,this._autoSellSettingBg.y + 24,"自动出售",2003199,88);
         this.createLabel(this._autoSellEnabledCheckBox.x + 95,this._autoSellEnabledCheckBox.y,"等级上限",64);
         this._autoSellLevelComboBox = this.createComboBox(this._autoSellEnabledCheckBox.x + 162,this._autoSellEnabledCheckBox.y,CN.GUAJI_LEVEL_COMBOX_STRS);
         this.createLabel(this._autoSellLevelComboBox.x + 88,this._autoSellEnabledCheckBox.y,"职业",48);
         this._autoSellJobComboBox = this.createComboBox(this._autoSellLevelComboBox.x + 140,this._autoSellEnabledCheckBox.y,CN.GUAJI_PROFESSION_COMBOX_STRS);
         this.createLabel(this._autoSellJobComboBox.x + 88,this._autoSellEnabledCheckBox.y,"品质≤",60);
         this._autoSellQualityComboBox = this.createComboBox(this._autoSellJobComboBox.x + 150,this._autoSellEnabledCheckBox.y,this.getAutoSellQualityItems());
         this._autoSellIngredientsCheckBox = this.createCheckBox(this._autoSellEnabledCheckBox.x,this._autoSellEnabledCheckBox.y + 26,"出售烹饪食材(12种)",2003199,160);
         this._autoSellFragmentsCheckBox = this.createCheckBox(this._autoSellIngredientsCheckBox.x + 170,this._autoSellIngredientsCheckBox.y,"出售技能书残卷",2003199,130);
         this._autoSellBooksCheckBox = this.createCheckBox(this._autoSellFragmentsCheckBox.x + 140,this._autoSellIngredientsCheckBox.y,"出售技能书",2003199,110);
         this._autoSellHintLabel = this.createLabel(this._autoSellEnabledCheckBox.x,this._autoSellIngredientsCheckBox.y + 26,"技能书自动排除奥义/轮回/秘籍（月读、天照、神罗天征等）",420,11184810);
         this.createLabel(this._autoSellEnabledCheckBox.x + 430,this._autoSellHintLabel.y,"强化星级≤",70);
         this._autoSellStrengthComboBox = this.createComboBox(this._autoSellEnabledCheckBox.x + 500,this._autoSellHintLabel.y,this.getAutoSellStrengthItems());
         this._autoSkillLabel = this.createLabel(this._battleSettingBg.x + UIConfig.CONTENT_GAP,this._battleSettingBg.y + UIConfig.CONTENT_GAP,CN.GUAJI_AUTO_SKILL_LABEL,80);
         this._skillComboBox = this.createComboBox(this._battleSettingBg.x + 87,this._autoSkillLabel.y + 1,null);
         this._autoSkillLabel1 = this.createLabel(this._skillComboBox.x + this._skillComboBox.width,this._autoSkillLabel.y,LangUtil.get("GUAJI_AUTO_SKILL_LABEL_1"),110);
         this._autoChongwuSkillLabel = this.createLabel(this._autoSkillLabel.x,this._autoSkillLabel.y + 24,CN.GUAJI_CHONGWU_AUTO_SKILL_LABEL,80);
         this._cwSkillComboBox = this.createComboBox(this._battleSettingBg.x + 87,this._autoChongwuSkillLabel.y + 1,null);
         this._autoChongwuSkillLabel1 = this.createLabel(this._cwSkillComboBox.x + this._cwSkillComboBox.width,this._autoChongwuSkillLabel.y,LangUtil.get("GUAJI_AUTO_SKILL_LABEL_1"),110);
         this._autoSkillCheckBox = this.createCheckBox(this._autoSkillLabel.x,this._cwSkillComboBox.y + this._cwSkillComboBox.height + 4,LangUtil.get("GUAJI_AUTO_SKILL_CHECK_BOX"),2003199,267);
         this._skillCheckBox = this.createCheckBox(this._autoSkillLabel.x,this._autoSkillCheckBox.y + this._autoSkillCheckBox.height + 2,CN.GUAJI_AUTO_WULIN_LABEL,2003199,101);
         this._cwSkillCheckBox = this.createCheckBox(this._autoSkillLabel.x + 100,this._skillCheckBox.y,CN.GUAJI_AUTO_ZHANYI_LABEL,2003199,167);
         this._zhangXianShuCheckBox = this.createCheckBox(this._autoSkillLabel.x,this._skillCheckBox.y + this._skillCheckBox.height + 2,LangUtil.get("GUAJI_ZHANGXIANSHU"),2003199,101);
         this._zaiShengCheckBox = this.createCheckBox(this._autoSkillLabel.x + 100,this._zhangXianShuCheckBox.y,LangUtil.get("GUAJI_CHUANGZAOZAISHENG"),2003199,167);
         this._shouHuCheckBox = this.createCheckBox(this._autoSkillLabel.x,this._zhangXianShuCheckBox.y + this._zhangXianShuCheckBox.height + 2,LangUtil.get("GUAJI_SHENGSIXIANGXUE"),2003199,101);
         this._autoUpgradeSkillCheckBox = this.createCheckBox(this._autoSkillLabel.x + 100,this._shouHuCheckBox.y,"自动升级技能",UIConfig.UI_YELLOW,167);
         this._battleRangeLabel = this.createLabel(this._autoSkillLabel.x,this._shouHuCheckBox.y + this._shouHuCheckBox.height + 4,CN.GUAJI_AUTO_BATTLE_RANGE_LABEL,112);
         this._rangeInput = this.createTextInput(this._autoSkillLabel.x + 115,this._battleRangeLabel.y,99);
         this._battleRangeLabel1 = this.createLabel(this._rangeInput.x + this._rangeInput.width,this._battleRangeLabel.y,LangUtil.get("GUAJIWINDOW_GE"));
         this._battleTimeLabel = this.createLabel(this._autoSkillLabel.x,this._battleRangeLabel.y + 24,CN.GUAJI_AUTO_BATTLE_TIME_LABEL,84);
         this._timeInput = this.createTextInput(this._battleTimeLabel.x + 85,this._battleTimeLabel.y,500);
         this._battleTimeLabel1 = this.createLabel(this._timeInput.x + this._timeInput.width,this._battleTimeLabel.y,LangUtil.get("BIGUAN_WINDOW_MINUTE"));
         this._unlimitedTimeCheckBox = this.createCheckBox(this._battleTimeLabel1.x + 30,this._battleTimeLabel.y,LangUtil.get("GUAJI_UNLIMITED_BATTLE_TIME"),14523967,110);
         this._daZuoCheckBox = this.createCheckBox(this._autoSkillLabel.x,this._timeInput.y + this._timeInput.height + 4,CN.GUAJI_AUTO_BATTLE_LABELS[0],14523967,267);
         this._avoidBossCheckBox = this.createCheckBox(this._autoSkillLabel.x,this._daZuoCheckBox.y + this._daZuoCheckBox.height + 3,CN.GUAJI_AUTO_BATTLE_LABELS[1],14523967,267);
         this._replyCheckBox = this.createCheckBox(this._autoSkillLabel.x,this._avoidBossCheckBox.y + this._avoidBossCheckBox.height + 3,CN.GUAJI_AUTO_BATTLE_LABELS[2],14523967,267);
         this._promptLabel = this.createLabel(415,_height - 27,CN.GUAJI_PROMPT,243,UIConfig.UI_GREEN);
         this._startBtn = this.createButton((_width - 163) / 2,this._promptLabel.y + 2,CN.GUAJI_START_LABEL,this.startGuaJi);
         this._startBtn.isScale9Grid = false;
         this._startBtn.width = UIConfig.btn_width_four;
         this._stopBtn = this.createButton(this._startBtn.x + this._startBtn.width + 40,this._startBtn.y,CN.GUAJI_STOP_LABEL,this.stopGuaJi);
         this._stopBtn.isScale9Grid = false;
         this._stopBtn.width = UIConfig.btn_width_four;
         this._autoSkillCheckBox.addEventListener(MouseEvent.CLICK,this.autoSkillHandler);
         this._skillCheckBox.addEventListener(MouseEvent.CLICK,this.clickCheckBoxHandler);
         this._cwSkillCheckBox.addEventListener(MouseEvent.CLICK,this.clickCheckBoxHandler);
         this._zhangXianShuCheckBox.addEventListener(MouseEvent.CLICK,this.clickCheckBoxHandler);
         this._zaiShengCheckBox.addEventListener(MouseEvent.CLICK,this.clickCheckBoxHandler);
         this._shouHuCheckBox.addEventListener(MouseEvent.CLICK,this.clickCheckBoxHandler);
         this._unlimitedTimeCheckBox.addEventListener(MouseEvent.CLICK,this.unlimitedTimeClickHandler);
      }
      
      private function removeStageHandler(param1:Event) : void
      {
         API.resetFocus();
      }
      
      public function setSelectedSkill(param1:int) : void
      {
         var _loc2_:* = undefined;
         for each(_loc2_ in this._skillComboBox.dataProvider.toArray())
         {
            if(_loc2_.data == param1)
            {
               this._skillComboBox.selectedItem = _loc2_;
               break;
            }
         }
      }
      
      private function getSkills() : Array
      {
         var _loc1_:Array = new Array();
         var _loc2_:Array = API.dataCenter.getAttackSkills();
         var _loc3_:int = _loc2_ ? int(_loc2_.length) : 0;
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            _loc1_.push({
               "label":StringTool.getSkillString(_loc2_[_loc4_]),
               "data":_loc2_[_loc4_]
            });
            _loc4_++;
         }
         return _loc1_;
      }
      
      public function setData(param1:GuaJiSettingInfoData) : void
      {
         if(param1)
         {
            this._settingInfo = param1;
            this.updateView();
         }
      }
      
      private function createButton(param1:Number, param2:Number, param3:String, param4:Function) : MButton3
      {
         var _loc5_:MButton3 = new MButtonF() as MButton3;
         _loc5_.x = param1;
         _loc5_.y = param2;
         _loc5_.text = param3;
         _loc5_.isScale9Grid = true;
         _loc5_.addEventListener(MouseEvent.CLICK,param4,false,0,true);
         addChild(_loc5_);
         return _loc5_;
      }
      
      private function createLabel(param1:Number, param2:Number, param3:String, param4:Number = 0, param5:uint = 16777215, param6:String = "left") : MGlowLabel
      {
         var _loc7_:MGlowLabel = new MGlowLabel();
         _loc7_.setPosition(param1,param2);
         _loc7_.color = param5;
         _loc7_.align = param6;
         if(param4 > 0)
         {
            _loc7_.adjustContent = false;
            _loc7_.width = param4;
         }
         _loc7_.text = param3;
         addChild(_loc7_);
         return _loc7_;
      }
      
      public function saveGuajiSettingResult() : void
      {
      }
      
      public function updateSkills() : void
      {
         this._skillComboBox.dataProvider = new DataProvider(this.getSkills());
      }
      
      private function clickCheckBoxHandler(param1:MouseEvent) : void
      {
         if(this._skillCheckBox.selected && this._zhangXianShuCheckBox.selected && this._zaiShengCheckBox.selected && this._shouHuCheckBox.selected && this._cwSkillCheckBox.selected)
         {
            this._autoSkillCheckBox.selected = true;
         }
         else
         {
            this._autoSkillCheckBox.selected = false;
         }
      }
      
      private function autoSellClickHandler(param1:MouseEvent) : void
      {
         if(VIPManager.getInstance().vipLevel >= VIPManager.GUAJI_AUTO_SELL_EQUIP_LEVEL)
         {
            return;
         }
         this._autoSellCheckBox.selected = false;
         API.ui.addNotice("自动出售装备需要VIP5才可使用");
      }
      
      private function unlimitedTimeClickHandler(param1:MouseEvent) : void
      {
         this.updateTimeInputState();
      }
      
      private function createComboBox(param1:Number, param2:Number, param3:Array) : MComboBox
      {
         var _loc4_:MComboBox = new MComboBox();
         _loc4_.x = param1;
         _loc4_.y = param2;
         _loc4_.width = 80;
         if(param3)
         {
            _loc4_.dataProvider = new DataProvider(param3);
         }
         addChild(_loc4_);
         return _loc4_;
      }
      
      private function addToStageHandler(param1:Event) : void
      {
         if(!this._isInit)
         {
            this._isInit = true;
            this._skillComboBox.dataProvider = new DataProvider(this.getSkills());
            this._cwSkillComboBox.dataProvider = new DataProvider(this.getPetSkills());
            this._settingInfo = CharacterConfig.getInstance() || new GuaJiSettingInfoData();
            this.updateView();
            this.loadAutoSellLocalConfig();
            this.setSelectedSkill(this._settingInfo.autoSkillId);
         }
      }
      
      private function startGuaJi(param1:MouseEvent) : void
      {
         if(VIPManager.getInstance().vipLevel < VIPManager.GUAJI_AUTO_SELL_EQUIP_LEVEL)
         {
            this._autoSellCheckBox.selected = false;
         }
         this._settingInfo.autoReplyHp = this._hpCheckBox.selected;
         this._settingInfo.autoReplyMp = this._mpCheckBox.selected;
         this._settingInfo.auotReplyHpType = this._hpComboBox.selectedIndex;
         this._settingInfo.auotReplyHpValue = Number(this._hpInput.text);
         this._settingInfo.auotReplyMpType = this._mpComboBox.selectedIndex;
         this._settingInfo.auotReplyMpValue = Number(this._mpInput.text);
         this._settingInfo.autoUseEpDrug = this._epCheckBox.selected;
         this._settingInfo.autoUseZhenQiDrug = this._zhenqiCheckBox.selected;
         this._settingInfo.autoUseChongWuEpDrug = this._cwEpCheckBox.selected;
         this._settingInfo.autoCollect = this._collectCheckBox.selected;
         this._settingInfo.collectProfession = this._professionComboBox.selectedIndex;
         this._settingInfo.collectLevelType = this._levelComboBox.selectedIndex;
         this._settingInfo.collectQuality = this._qulityComboBox.selectedIndex;
         this._settingInfo.isCollectQuestion = this._clQuestCheckBox.selected;
         this._settingInfo.isCollectDrug = this._clDrugCheckBox.selected;
         this._settingInfo.isCollectMoney = this._clMoneyCheckBox.selected;
         this._settingInfo.autoSellPickedEquip = this._autoSellCheckBox.selected;
         this._settingInfo.isCollectCaiLiao = this._clCaiLiaoCheckBox.selected;
         this._settingInfo.isCollectOthers = this._clOthersCheckBox.selected;
         this._settingInfo.autoSkillType = this._skillComboBox.selectedIndex;
         this._settingInfo.autoChongWuSkillType = this._cwSkillComboBox.selectedIndex;
         this._settingInfo.autoWulinEffect = this._skillCheckBox.selected;
         this._settingInfo.autoZhanYiEffect = this._cwSkillCheckBox.selected;
         this._settingInfo.autoZhangXian = this._zhangXianShuCheckBox.selected;
         this._settingInfo.autoZaiSheng = this._zaiShengCheckBox.selected;
         this._settingInfo.autoShouhu = this._shouHuCheckBox.selected;
         this._settingInfo.autoUpgradeSkill = this._autoUpgradeSkillCheckBox.selected;
         this._settingInfo.autoBattleRange = Number(this._rangeInput.text);
         this._settingInfo.autoBattleTime = Number(this._timeInput.text);
         this._settingInfo.unlimitedAutoBattleTime = this._unlimitedTimeCheckBox.selected;
         this._settingInfo.autoDaZuo = this._daZuoCheckBox.selected;
         this._settingInfo.autoAvoidBoss = this._avoidBossCheckBox.selected;
         this._settingInfo.autoReply = this._replyCheckBox.selected;
         this._settingInfo.autoSkillId = this._skillComboBox.selectedItem.data;
         this._settingInfo.autoChongwuSkillId = this._cwSkillComboBox.selectedItem.data;
         this._settingInfo.collectLevel = this._levelComboBox.selectedItem.data;
         this._settingInfo.autoSellEnabled = this._autoSellEnabledCheckBox.selected;
         this._settingInfo.autoSellIngredients = this._autoSellIngredientsCheckBox.selected;
         this._settingInfo.autoSellFragments = this._autoSellFragmentsCheckBox.selected;
         this._settingInfo.autoSellBooks = this._autoSellBooksCheckBox.selected;
         this._settingInfo.autoSellMaxLevel = int(this._autoSellLevelComboBox.selectedItem.data);
         this._settingInfo.autoSellJobIndex = this._autoSellJobComboBox.selectedIndex;
         this._settingInfo.autoSellMaxQuality = int(this._autoSellQualityComboBox.selectedItem.data);
         this.saveAutoSellLocalConfig();
         var _loc3_:int = (this._autoSellEnabledCheckBox.selected ? 1 : 0) | (this._autoSellIngredientsCheckBox.selected ? 2 : 0) | (this._autoSellFragmentsCheckBox.selected ? 4 : 0) | (this._autoSellBooksCheckBox.selected ? 8 : 0) | (int(this._autoSellStrengthComboBox.selectedItem.data) << 5);
         API.client.requestAutoSellConfig(_loc3_,this._settingInfo.autoSellMaxLevel,this._settingInfo.autoSellJobIndex,this._settingInfo.autoSellMaxQuality);
         API.ui.content.charactorInfoPane.setReplyMpAndHp(this._settingInfo.auotReplyHpValue,this._settingInfo.auotReplyMpValue);
         var _loc2_:GuaJiEvent = new GuaJiEvent(GuaJiEvent.START_GUAJI);
         _loc2_.settingInfo = this._settingInfo;
         EventManager.dispatchEvent(_loc2_);
         onCloseBtnClick(null);
      }
      
      private function getAutoSellQualityItems() : Array
      {
         return [{
            "label":"不限",
            "data":0
         },{
            "label":"≤1阶",
            "data":1
         },{
            "label":"≤2阶",
            "data":2
         },{
            "label":"≤3阶",
            "data":3
         },{
            "label":"≤4阶",
            "data":4
         },{
            "label":"≤5阶",
            "data":5
         },{
            "label":"≤6阶",
            "data":6
         }];
      }
      
      private function getAutoSellStrengthItems() : Array
      {
         var _loc1_:Array = [];
         var _loc2_:Array = [6,7,8,9,10,12,15,17,19,20];
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_.length)
         {
            _loc1_.push({
               "label":"≤" + _loc2_[_loc3_] + "星",
               "data":_loc2_[_loc3_]
            });
            _loc3_++;
         }
         _loc1_.push({
            "label":"不限",
            "data":31
         });
         return _loc1_;
      }
      
      private function getAutoSellStrengthIndex(param1:int) : int
      {
         var _loc2_:* = undefined;
         var _loc3_:int = 0;
         for each(_loc2_ in this._autoSellStrengthComboBox.dataProvider.toArray())
         {
            if(int(_loc2_.data) == param1)
            {
               return _loc3_;
            }
            _loc3_++;
         }
         return 0;
      }
      
      private function getAutoSellLevelIndex(param1:int) : int
      {
         var _loc2_:* = undefined;
         var _loc3_:int = 0;
         for each(_loc2_ in this._autoSellLevelComboBox.dataProvider.toArray())
         {
            if(int(_loc2_.data) == param1)
            {
               return _loc3_;
            }
            _loc3_++;
         }
         return 0;
      }
      
      private function loadAutoSellLocalConfig() : void
      {
         var _loc1_:Object = LocalStorageInternal.getInstance().read("nyaAutoSell");
         if(!_loc1_)
         {
            return;
         }
         this._autoSellEnabledCheckBox.selected = Boolean(_loc1_.enabled);
         this._autoSellIngredientsCheckBox.selected = Boolean(_loc1_.ingredients);
         this._autoSellFragmentsCheckBox.selected = Boolean(_loc1_.fragments);
         this._autoSellBooksCheckBox.selected = Boolean(_loc1_.books);
         this._autoSellStrengthComboBox.selectedIndex = this.getAutoSellStrengthIndex(_loc1_.hasOwnProperty("maxStrength") ? int(_loc1_.maxStrength) : (Boolean(_loc1_.strengthened) ? 31 : 6));
         this._autoSellLevelComboBox.selectedIndex = this.getAutoSellLevelIndex(int(_loc1_.maxLevel));
         this._autoSellJobComboBox.selectedIndex = int(_loc1_.jobIndex);
         this._autoSellQualityComboBox.selectedIndex = int(_loc1_.maxQuality);
         this._settingInfo.autoSellEnabled = this._autoSellEnabledCheckBox.selected;
         this._settingInfo.autoSellIngredients = this._autoSellIngredientsCheckBox.selected;
         this._settingInfo.autoSellFragments = this._autoSellFragmentsCheckBox.selected;
         this._settingInfo.autoSellBooks = this._autoSellBooksCheckBox.selected;
         this._settingInfo.autoSellMaxLevel = int(this._autoSellLevelComboBox.selectedItem.data);
         this._settingInfo.autoSellJobIndex = this._autoSellJobComboBox.selectedIndex;
         this._settingInfo.autoSellMaxQuality = int(this._autoSellQualityComboBox.selectedItem.data);
      }
      
      private function saveAutoSellLocalConfig() : void
      {
         var _loc1_:Object = {
            "enabled":this._autoSellEnabledCheckBox.selected,
            "ingredients":this._autoSellIngredientsCheckBox.selected,
            "fragments":this._autoSellFragmentsCheckBox.selected,
            "books":this._autoSellBooksCheckBox.selected,
            "maxStrength":int(this._autoSellStrengthComboBox.selectedItem.data),
            "maxLevel":int(this._autoSellLevelComboBox.selectedItem.data),
            "jobIndex":this._autoSellJobComboBox.selectedIndex,
            "maxQuality":int(this._autoSellQualityComboBox.selectedItem.data)
         };
         LocalStorageInternal.getInstance().write("nyaAutoSell",_loc1_);
      }
      
      private function getPetSkills() : Array
      {
         var _loc1_:Array = new Array();
         var _loc2_:Array = API.dataCenter.getPetAttackSkills();
         var _loc3_:int = _loc2_ ? int(_loc2_.length) : 0;
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            _loc1_.push({
               "label":StringTool.getPetSkillString(_loc2_[_loc4_]),
               "data":_loc2_[_loc4_]
            });
            _loc4_++;
         }
         if(_loc4_ == 0)
         {
            _loc1_.push({
               "label":"-",
               "data":-1
            });
         }
         return _loc1_;
      }
      
      public function setReplyMpAndHp(param1:Number, param2:Number) : void
      {
         if(!this._settingInfo)
         {
            return;
         }
         this._hpInput.text = this._settingInfo.auotReplyHpValue + "";
         this._mpInput.text = this._settingInfo.auotReplyMpValue + "";
      }
      
      public function setSelectedPetSkill(param1:int) : void
      {
         var _loc2_:* = undefined;
         for each(_loc2_ in this._cwSkillComboBox.dataProvider.toArray())
         {
            if(_loc2_.data == param1)
            {
               this._cwSkillComboBox.selectedItem = _loc2_;
               break;
            }
         }
      }
      
      public function update() : void
      {
         this._cwSkillComboBox.dataProvider = new DataProvider(this.getPetSkills());
      }
      
      private function updateTimeInputState() : void
      {
         if(!this._timeInput || !this._unlimitedTimeCheckBox)
         {
            return;
         }
         this._timeInput.enableInput = !this._unlimitedTimeCheckBox.selected;
      }
      
      private function updateAutoSellVipState() : void
      {
         if(!this._autoSellCheckBox)
         {
            return;
         }
         if(VIPManager.getInstance().vipLevel < VIPManager.GUAJI_AUTO_SELL_EQUIP_LEVEL)
         {
            this._autoSellCheckBox.selected = false;
            this._autoSellCheckBox.enabled = false;
            this._settingInfo.autoSellPickedEquip = false;
            this._autoSellCheckBox.text = LangUtil.get("GUAJI_AUTO_SELL_PICKED_EQUIP") + "(VIP5)";
         }
         else
         {
            this._autoSellCheckBox.enabled = true;
            this._autoSellCheckBox.text = LangUtil.get("GUAJI_AUTO_SELL_PICKED_EQUIP");
         }
      }
      
      private function createCheckBox(param1:Number, param2:Number, param3:String, param4:uint = 2003199, param5:Number = 0) : MCheckBox
      {
         var _loc6_:MCheckBox = new MCheckBoxF();
         _loc6_.x = param1;
         _loc6_.y = param2;
         if(param5 > 0)
         {
            _loc6_.isScale9Grid = false;
            _loc6_.width = param5;
         }
         _loc6_.text = param3;
         _loc6_.textColor = param4;
         addChild(_loc6_);
         return _loc6_;
      }
      
      private function stopGuaJi(param1:MouseEvent) : void
      {
         var _loc2_:GuaJiEvent = new GuaJiEvent(GuaJiEvent.STOP_GUAJI);
         EventManager.dispatchEvent(_loc2_);
      }
   }
}

