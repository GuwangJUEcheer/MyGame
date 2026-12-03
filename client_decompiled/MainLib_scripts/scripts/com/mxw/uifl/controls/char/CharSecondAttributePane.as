package com.mxw.uifl.controls.char
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtilUI;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.text.TextField;
   
   public class CharSecondAttributePane extends Sprite
   {
      
      public var strongCell:CharInfoCell;
      
      public var attackSpeedCell:CharInfoCell;
      
      public var attackCell:CharInfoCell;
      
      public var secondAttrTitle:TextField;
      
      public var avoidRatioCell:CharInfoCell;
      
      public var defenceCell:CharInfoCell;
      
      private var _zhanDouShuXing:DisplayObject;
      
      public var extraAttrBtn:MButton3;
      
      public var moveSpeedCell:CharInfoCell;
      
      public function CharSecondAttributePane()
      {
         super();
         this.init();
      }
      
      private function setToolTip() : void
      {
         MToolTipText.createToolTip(stage,this.attackCell.infoLabel,CN.CHAR_SECOND_ATTR_ATTACK_TIP);
         MToolTipText.createToolTip(stage,this.defenceCell.infoLabel,CN.CHAR_SECOND_ATTR_DEFENCE_TIP);
         MToolTipText.createToolTip(stage,this.strongCell.infoLabel,CN.CHAR_SECOND_ATTR_STRONG_TIP);
         MToolTipText.createToolTip(stage,this.avoidRatioCell.infoLabel,CN.CHAR_SECOND_ATTR_AVOID_TIP);
         MToolTipText.createToolTip(stage,this.attackSpeedCell.infoLabel,CN.CHAR_SECOND_ATTR_ATTACK_SPEED_TIP);
         MToolTipText.createToolTip(stage,this.moveSpeedCell.infoLabel,CN.CHAR_SECOND_ATTR_MOVE_SPEED_TIP);
      }
      
      private function init() : void
      {
         this._zhanDouShuXing = BaseUtil.getLabel2(LangUtilUI.get("UI_66"),56);
         this._zhanDouShuXing.x = 62;
         this._zhanDouShuXing.y = 2;
         addChild(this._zhanDouShuXing);
         this.attackCell.init(CN.CHAR_SECOND_ATTR_ATTACK,134,60,UIConfig.UI_ORANGE);
         this.defenceCell.init(CN.CHAR_SECOND_ATTR_DEFENCE,134,60,UIConfig.UI_ORANGE);
         this.strongCell.init(CN.CHAR_SECOND_ATTR_STRONG,134,60,UIConfig.UI_ORANGE);
         this.avoidRatioCell.init(CN.CHAR_SECOND_ATTR_AVOID,134,60,UIConfig.UI_ORANGE);
         this.attackSpeedCell.init(CN.CHAR_SECOND_ATTR_ATTACK_SPEED,134,60,UIConfig.UI_GREEN,UIConfig.UI_GREEN);
         this.moveSpeedCell.init(CN.CHAR_SECOND_ATTR_MOVE_SPEED,134,60,UIConfig.UI_GREEN,UIConfig.UI_GREEN);
         this.extraAttrBtn = new CharWindowMArrowBtnF();
         this.extraAttrBtn.text = "";
         this.extraAttrBtn.width = 20;
         this.extraAttrBtn.height = 20;
         this.extraAttrBtn.x = this._zhanDouShuXing.x + this._zhanDouShuXing.width + 18;
         this.extraAttrBtn.y = this._zhanDouShuXing.y - 4;
         addChild(this.extraAttrBtn);
         this.setToolTip();
      }
      
      public function setData(param1:Object) : void
      {
         this.attackCell.text = param1.atk;
         this.defenceCell.text = param1.def;
         this.strongCell.text = param1.hasOwnProperty("bsk") ? param1.bsk : "0";
         this.avoidRatioCell.text = param1.avd;
         this.attackSpeedCell.text = param1.hasOwnProperty("attackSpeed") ? param1.attackSpeed : "0";
         this.moveSpeedCell.text = param1.hasOwnProperty("moveSpeed") ? param1.moveSpeed : "0";
      }
      
      public function setTitleText(param1:String) : void
      {
         this._zhanDouShuXing.text = param1;
         this.extraAttrBtn.x = this._zhanDouShuXing.x + this._zhanDouShuXing.width + 18;
      }
   }
}

