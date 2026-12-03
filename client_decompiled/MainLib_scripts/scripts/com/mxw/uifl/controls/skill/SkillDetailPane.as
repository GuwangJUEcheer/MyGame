package com.mxw.uifl.controls.skill
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.PicTool;
   import com.mxw.uifl.base.controls.Box;
   import com.mxw.uifl.base.controls.MBar;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.text.TextField;
   
   public class SkillDetailPane extends Sprite
   {
      
      public var mEffectInstructionLabel:MLabel;
      
      public var typeText:TextField;
      
      public var practiseLabel:TextField;
      
      public var effectInstructionText:TextField;
      
      public var skillStudyConditionPane:SkillStudyConditionPane;
      
      public var mTypeText:MLabel;
      
      public var mFloorLabel:MLabel;
      
      private var _data:Object;
      
      public var mPractiseLabel:MLabel;
      
      public var mAttackTargetLabel:MLabel;
      
      public var attackRangeLabel:TextField;
      
      public var attackRangeText:TextField;
      
      private var _isTab3:Boolean;
      
      public var mAttackRangeLabel:MLabel;
      
      private var moveY:int;
      
      public var effectInstructionLabel:TextField;
      
      public var attackTargetText:TextField;
      
      public var floorLabel:TextField;
      
      public var skillNameText:TextField;
      
      public var effectInstructionBox:Box;
      
      public var skillIconBg:Sprite;
      
      public var mAttackTargetText:MLabel;
      
      public var skillUnopenPane:SkillUnopenPane;
      
      public var floorText:TextField;
      
      public var mSkillNameText:MLabel;
      
      public var detailBackground:Sprite;
      
      public var typeLabel:TextField;
      
      public var practiseBar:MBar;
      
      public var mFloorText:MLabel;
      
      public var mTypeLabel:MLabel;
      
      public var skillUpgradeConditionPane:SkillUpgradeConditionPane;
      
      public var mAttackRangeText:MLabel;
      
      private var icon:MovieClip;
      
      public var attackTargetLabel:TextField;
      
      public function SkillDetailPane()
      {
         super();
         this.detailBackground.width += 1;
         --this.skillStudyConditionPane.x;
         this.skillUpgradeConditionPane.x += 1;
         this.skillUnopenPane.x = this.skillUnopenPane.x;
         this.skillUpgradeConditionPane.visible = false;
         this.skillUnopenPane.visible = false;
         removeChild(this.effectInstructionText);
         this.effectInstructionBox = new Box();
         this.effectInstructionBox.setSize(196,120);
         this.effectInstructionBox.setPosition(14,146);
         addChild(this.effectInstructionBox);
         this.effectInstructionBox.addContentChild(this.effectInstructionText);
         this.effectInstructionText.x = 0;
         this.effectInstructionText.y = 0;
         this.effectInstructionText.mouseEnabled = this.effectInstructionText.selectable = false;
         this.effectInstructionText.filters = BaseUtil.getGlowFilter();
         BaseUtil.setAsCommonFont(this.effectInstructionText);
         this.mSkillNameText = BaseUtil.getLabel("",16774656);
         this.setLabel(this.mSkillNameText,74,7,110);
         this.mFloorLabel = BaseUtil.getLabel(CN.SKILL_FLOOR,16748800);
         this.setLabel(this.mFloorLabel,74,26,32);
         this.mFloorText = BaseUtil.getLabel("",16748800);
         this.setLabel(this.mFloorText,110,26,110);
         this.mTypeLabel = BaseUtil.getLabel(CN.SKILL_TYPE,16748800);
         this.setLabel(this.mTypeLabel,14,54,54);
         this.mTypeText = BaseUtil.getLabel("",65280);
         this.setLabel(this.mTypeText,74,54,120);
         this.mPractiseLabel = BaseUtil.getLabel(CN.SKILL_PRACTISE_PERCENT,16748800);
         this.setLabel(this.mPractiseLabel,14,72,54);
         this.mAttackTargetLabel = BaseUtil.getLabel(CN.SKILL_ATTACK_TARGET,16748800);
         this.setLabel(this.mAttackTargetLabel,14,90,54);
         this.mAttackTargetText = BaseUtil.getLabel("",65280);
         this.setLabel(this.mAttackTargetText,74,90,120);
         this.mAttackRangeLabel = BaseUtil.getLabel(CN.SKILL_ATTACK_RANGE,16748800);
         this.setLabel(this.mAttackRangeLabel,14,108,54);
         this.mAttackRangeText = BaseUtil.getLabel("",65280);
         this.setLabel(this.mAttackRangeText,74,108,120);
         this.mEffectInstructionLabel = BaseUtil.getLabel(CN.SKILL_EFFECT_INSTRUCTION,16748800);
         this.setLabel(this.mEffectInstructionLabel,14,126,54);
         this.skillNameText.visible = this.floorLabel.visible = this.floorText.visible = this.typeLabel.visible = this.typeText.visible = this.practiseLabel.visible = this.attackTargetLabel.visible = this.attackTargetText.visible = this.attackRangeLabel.visible = this.attackRangeText.visible = this.effectInstructionLabel.visible = false;
         this.effectInstructionText.text = "";
         this.practiseBar.showPercent = true;
         this.practiseBar.setData(-1,-1);
         this.moveY = this.attackTargetLabel.y - this.practiseLabel.y;
         this.setPractiseBarVisible(false);
      }
      
      private function setLabel(param1:MLabel, param2:int, param3:int, param4:int) : void
      {
         param1.x = param2;
         param1.y = param3;
         param1.adjustContent = false;
         param1.width = param4;
         addChild(param1);
      }
      
      public function setData(param1:Object, param2:Boolean) : void
      {
         this._data = param1;
         this._isTab3 = param2;
         this.setPractiseBarVisible(param1.isStudied);
         if(this.icon)
         {
            this.skillIconBg.removeChild(this.icon);
            this.icon = null;
         }
         this.icon = PicTool.getSkillPic(param1.id);
         if(this.icon)
         {
            this.icon.x = this.icon.y = 3;
            this.skillIconBg.addChild(this.icon);
         }
         this.mSkillNameText.text = param1.name ? param1.name : "";
         this.mFloorText.text = param1.floor;
         this.mTypeText.text = CN.SKILL_TYPES[param1.type];
         this.practiseBar.setData(param1.upgradeCurrentBreath,param1.upgradeReqTotalBreath);
         this.mAttackTargetText.text = param1.id == 4012 ? "单体/范围" : CN.SKILL_ATTACK_RANGES[param1.attackTarget];
         this.mAttackRangeText.text = param1.attackRange ? param1.attackRange : "";
         this.effectInstructionText.htmlText = param1.effectInstruction ? BaseUtil.formatStr(param1.effectInstruction) : "";
         this.effectInstructionText.height = this.effectInstructionText.textHeight + 6;
         this.effectInstructionBox.invalidateLayout();
         if(param1.isStudied)
         {
            this.skillUpgradeConditionPane.setData(param1);
         }
         else
         {
            this.skillStudyConditionPane.setData(param1);
         }
         if(int(param1.id / 100) == 32 || param1.id == 4009)
         {
            this.skillUpgradeConditionPane.visible = param1.isStudied;
            this.skillStudyConditionPane.visible = !param1.isStudied;
            this.skillUnopenPane.visible = false;
         }
         else
         {
            this.skillUpgradeConditionPane.visible = !param1.notUpgradable && Boolean(param1.isStudied) && !param2;
            this.skillStudyConditionPane.visible = !param1.isStudied && !param2;
            this.skillUnopenPane.visible = param2;
         }
      }
      
      public function isMyself(param1:Boolean) : void
      {
         this.skillStudyConditionPane.isMyself(param1);
         this.skillUpgradeConditionPane.isMyself(param1);
      }
      
      public function onDatReady() : void
      {
         if(this._data)
         {
            this.setData(this._data,this._isTab3);
         }
      }
      
      public function refreshDetailData() : void
      {
         this.skillUpgradeConditionPane.refresh();
         this.skillStudyConditionPane.refresh();
      }
      
      private function setPractiseBarVisible(param1:Boolean) : void
      {
         if(this.mPractiseLabel.visible != param1)
         {
            this.mPractiseLabel.visible = this.practiseBar.visible = param1;
            if(param1)
            {
               this.mAttackTargetLabel.y += this.moveY;
               this.mAttackRangeLabel.y += this.moveY;
               this.mEffectInstructionLabel.y += this.moveY;
               this.mAttackTargetText.y += this.moveY;
               this.mAttackRangeText.y += this.moveY;
               this.effectInstructionBox.y += this.moveY;
            }
            else
            {
               this.mAttackTargetLabel.y -= this.moveY;
               this.mAttackRangeLabel.y -= this.moveY;
               this.mEffectInstructionLabel.y -= this.moveY;
               this.mAttackTargetText.y -= this.moveY;
               this.mAttackRangeText.y -= this.moveY;
               this.effectInstructionBox.y -= this.moveY;
            }
         }
      }
   }
}

