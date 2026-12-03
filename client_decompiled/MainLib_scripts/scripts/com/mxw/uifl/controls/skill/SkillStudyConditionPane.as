package com.mxw.uifl.controls.skill
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.LangUtilUI;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.Style;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.tips.MToolTipItem;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.familly.FamillyManager;
   import com.mxw.uifl.controls.jingMai.JingMaiSource;
   import com.mxw.uifl.controls.jingMai.TongshuSource;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import com.mxw.uifl.events.SkillWindowEvent;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFormatAlign;
   
   public class SkillStudyConditionPane extends Sprite
   {
      
      private var _data:Object;
      
      public var reqLevelLabel:TextField;
      
      public var troopContributionLabel:TextField;
      
      private var reqInstructionText_y:int = 82;
      
      public var reqSkillText:TextField;
      
      public var _isMyself:Boolean = true;
      
      public var mReqLevelLabel:MLabel;
      
      public var mReqSkillText:MLabel;
      
      private var boolToolTip:MToolTipItem;
      
      public var mTipText:MLabel;
      
      public var troopContributionText:TextField;
      
      public var reqLevelText:TextField;
      
      public var skillIconBg:Sprite;
      
      public var reqInstructionText:TextField;
      
      public var mTroopContributionLabel:MLabel;
      
      public var reqSkillLabel:TextField;
      
      public var mTroopContributionText:MLabel;
      
      private var _icon:MovieClip;
      
      public var studyBtn:MButton3;
      
      public var tipText:TextField;
      
      public var mReqSkillLabel:MLabel;
      
      private var _xueXiFangFa:DisplayObject;
      
      public function SkillStudyConditionPane()
      {
         super();
         this._xueXiFangFa = BaseUtil.getLabel2(LangUtilUI.get("UI_55"),56);
         this._xueXiFangFa.x = 77;
         this._xueXiFangFa.y = 1;
         addChild(this._xueXiFangFa);
         this.reqLevelLabel.visible = false;
         this.reqSkillLabel.visible = false;
         this.troopContributionLabel.visible = false;
         this.tipText.visible = false;
         this.reqSkillText.visible = false;
         this.troopContributionText.visible = false;
         BaseUtil.setAsCommonFont(this.reqInstructionText);
         this.reqLevelText.filters = this.reqInstructionText.filters = BaseUtil.getGlowFilter();
         this.mTipText = this.createLabel(CN.SKILL_DRAG_TIP,65280,0,120,200);
         this.mTipText.align = TextFormatAlign.CENTER;
         this.mReqLevelLabel = this.createLabel(CN.SKILL_STUDY_REQ_LEVEL,16748800,7,24,54);
         this.mReqSkillLabel = this.createLabel(CN.SKILL_STUDY_REQ_ITEM,16748800,7,42,54);
         this.mReqSkillText = this.createLabel("",65280,67,42,74);
         this.mTroopContributionLabel = this.createLabel(CN.SKILL_STUDY_ZU_GONG,16748800,7,60,54);
         this.mTroopContributionText = this.createLabel("",16748800,66,60,54);
         this.mTroopContributionLabel.visible = this.mTroopContributionText.visible = false;
         this.reqInstructionText.y = this.reqInstructionText_y;
         this.removeData();
         this.studyBtn.text = CN.SKILL_STUDY_BTN;
         this.studyBtn.enabled = false;
         this.studyBtn.width = UIConfig.btn_width_four;
         this.studyBtn.addEventListener(MouseEvent.CLICK,this.__study,false,0,true);
      }
      
      public function setData(param1:Object) : void
      {
         var _loc2_:Boolean = false;
         var _loc3_:String = null;
         var _loc4_:ItemData = null;
         this.removeData();
         if(param1)
         {
            this._data = param1;
            if(param1.studyReqSkillId < 0)
            {
               this.skillIconBg.visible = false;
               this.studyBtn.visible = false;
            }
            else
            {
               this.skillIconBg.visible = true;
               this.studyBtn.visible = true;
               this._icon = PicTool.getItemPic(param1.studyReqSkillId);
            }
            _loc2_ = true;
            if(this._icon)
            {
               this._icon.x = 3;
               this._icon.y = 3;
               this._icon.filters = API.dataCenter.isBagExistItem(param1.studyReqSkillId) == 0 ? Style.getDisableFilter() : null;
               this.skillIconBg.addChild(this._icon);
               _loc4_ = ItemFactory.createSingleItem(param1.studyReqSkillId);
               _loc4_.isShowCanTrade = -1;
               this.boolToolTip = MToolTipItem.createToolTip(PopUpMananger.stage,this._icon,_loc4_);
            }
            this.reqLevelText.text = param1.studyReqLevel;
            this.reqLevelText.textColor = API.dataCenter.stats.level >= param1.studyReqLevel ? 32262 : 14681092;
            _loc3_ = StringTool.getItemString(param1.studyReqSkillId);
            this.mReqSkillText.text = _loc3_ ? "《" + _loc3_ + "》" : "-";
            this.mReqSkillText.color = API.dataCenter.isBagExistItem(param1.studyReqSkillId) > 0 || param1.studyReqSkillId < 0 ? 32262 : 14681092;
            this.reqInstructionText.text = param1.studyReqInstruction;
            if(param1.studyReqBanggong > 0 && FamillyManager.getInstance().hasFamilly)
            {
               this.reqInstructionText.text = "已加入家族，达到 " + param1.studyReqLevel + " 级并满足家族贡献条件后可学习。";
            }
            if(this._isMyself)
            {
               this.studyBtn.enabled = API.dataCenter.stats.level >= param1.studyReqLevel && API.dataCenter.isBagExistItem(param1.studyReqSkillId) > 0 && Boolean(param1.isCanStudy);
            }
            else
            {
               this.studyBtn.enabled = false;
            }
            if(param1.studyReqBanggong > 0)
            {
               this.reqInstructionText.y = this.reqInstructionText_y;
               this.mTroopContributionLabel.visible = this.mTroopContributionText.visible = true;
               this.mTroopContributionLabel.text = LangUtil.get("SKILL_STUDY_ZU_GONG");
               this.mTroopContributionText.text = param1.studyReqBanggong;
               this.mTroopContributionText.color = FamillyManager.getInstance().gongXianLeafValue >= param1.studyReqBanggong ? 32262 : 14681092;
            }
            else if(param1.hasOwnProperty("studyReqMai") && param1.studyReqMai > 0)
            {
               this.reqInstructionText.y = this.reqInstructionText_y;
               this.mTroopContributionLabel.visible = this.mTroopContributionText.visible = true;
               this.mTroopContributionLabel.text = LangUtil.get("SKILLSTUDYCONDITION_PANE_LABLE");
               this.mTroopContributionText.text = CN.replaceString(LangUtil.get("SKILLSTUDYCONDITION_PANE_TEXT"),param1.studyReqMai > 8 ? LangUtil.get("SKILLSTUDYCONDITION_PANE_LI") + (param1.studyReqMai - 8) : param1.studyReqMai);
               this.mTroopContributionText.color = JingMaiSource.getInstance().getThroughMaiNumber() >= param1.studyReqMai ? 32262 : 14681092;
            }
            else if(param1.hasOwnProperty("studyReqXielunyan") && param1.studyReqXielunyan > 0)
            {
               this.reqInstructionText.y = this.reqInstructionText_y;
               this.mTroopContributionLabel.visible = this.mTroopContributionText.visible = true;
               this.mTroopContributionLabel.text = LangUtil.get("SKILLSTUDYCONDITION_PANE_XUYAO_XIELUNYAN");
               this.mTroopContributionText.text = CN.SKILLSTUDYCONDITION_XUYAO_XIELUNYAN[int(param1.studyReqXielunyan)];
               this.mTroopContributionText.color = TongshuSource.getInstance().getXielunyanStage(int(param1.studyReqXielunyan)) ? 32262 : 14681092;
            }
            else
            {
               this.mTroopContributionLabel.visible = this.mTroopContributionText.visible = false;
               this.reqInstructionText.y = this.mTroopContributionText.y;
            }
            this.setTroopContributionTextXY();
         }
      }
      
      private function setTroopContributionTextXY() : void
      {
      }
      
      private function removeData() : void
      {
         if(this._icon)
         {
            this.skillIconBg.removeChild(this._icon);
            this._icon = null;
         }
         if(this.boolToolTip)
         {
            this.boolToolTip.removeTip();
            this.boolToolTip = null;
         }
         this.reqLevelText.text = this.mReqSkillText.text = this.reqInstructionText.text = "";
         this.studyBtn.enabled = false;
      }
      
      private function createLabel(param1:String, param2:uint, param3:int, param4:int, param5:int) : MLabel
      {
         var _loc6_:MLabel = BaseUtil.getLabel(param1,param2);
         _loc6_.adjustContent = false;
         _loc6_.x = param3;
         _loc6_.y = param4;
         _loc6_.width = param5 + 6;
         addChild(_loc6_);
         return _loc6_;
      }
      
      public function refresh() : void
      {
         if(visible)
         {
            this.setData(this._data);
         }
      }
      
      public function isMyself(param1:Boolean) : void
      {
         this._isMyself = param1;
      }
      
      private function __study(param1:MouseEvent) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         var _loc2_:SkillWindowEvent = new SkillWindowEvent(SkillWindowEvent.STUDY);
         _loc2_.skillId = this._data.id;
         EventManager.dispatchEvent(_loc2_);
      }
   }
}

