package com.mxw.uifl.controls.char
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtilUI;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import com.mxw.uifl.events.CharWindowEvent;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   
   public class CharAddPointPane extends Sprite
   {
      
      public var intelligenceCell:CharInfoCell;
      
      public var strengthCell:CharInfoCell;
      
      public var pointLabel:TextField;
      
      public var dexterityCell:CharInfoCell;
      
      public var recommendBtn:MButton3;
      
      public var mPointLabel:MLabel;
      
      private var _recommendPoint:Object;
      
      private var cells:Array;
      
      public var pointText:TextField;
      
      public var okBtn:MButton3;
      
      private var _ability:int;
      
      private var _value:Object;
      
      public var luckCell:CharInfoCell;
      
      private var _jiaDianShuXing:DisplayObject;
      
      public function CharAddPointPane()
      {
         var _loc1_:CharInfoCell = null;
         super();
         this._jiaDianShuXing = BaseUtil.getLabel2(LangUtilUI.get("UI_28"),56);
         this._jiaDianShuXing.x = 62;
         addChild(this._jiaDianShuXing);
         this.cells = [this.strengthCell,this.dexterityCell,this.intelligenceCell,this.luckCell];
         this.strengthCell.init(CN.CHAR_FIRST_ATTR_ATTACK,82,42,UIConfig.UI_ORANGE,UIConfig.UI_ORANGE);
         this.dexterityCell.init(CN.CHAR_FIRST_ATTR_DEFENCE,82,42,UIConfig.UI_ORANGE,UIConfig.UI_ORANGE);
         this.intelligenceCell.init(CN.CHAR_FIRST_ATTR_DEXTERITY,82,42,UIConfig.UI_ORANGE,UIConfig.UI_ORANGE);
         this.luckCell.init(CN.CHAR_FIRST_ATTR_STRENGTH,82,42,UIConfig.UI_ORANGE,UIConfig.UI_ORANGE);
         this.strengthCell.setInputTextWidth();
         this.dexterityCell.setInputTextWidth();
         this.intelligenceCell.setInputTextWidth();
         this.luckCell.setInputTextWidth();
         this.pointText.filters = BaseUtil.getGlowFilter();
         this.pointText.text = "0";
         this.pointLabel.visible = false;
         this.mPointLabel = BaseUtil.getLabel(CN.CHARACTOR_POTENTIAL,this.pointLabel.textColor);
         this.mPointLabel.width = 42;
         this.mPointLabel.adjustContent = false;
         this.mPointLabel.x = this.pointLabel.x + 4;
         this.mPointLabel.y = this.pointLabel.y - 4;
         addChild(this.mPointLabel);
         this.pointText.x += 1;
         for each(_loc1_ in this.cells)
         {
            _loc1_.addAllPointBtn.addEventListener(MouseEvent.CLICK,this._addAllPoint,false,0,true);
            _loc1_.addPointBtn.addEventListener(MouseEvent.CLICK,this._addPoint,false,0,true);
            _loc1_.minusPointBtn.addEventListener(MouseEvent.CLICK,this._minusPoint,false,0,true);
            _loc1_.minusAllPointBtn.addEventListener(MouseEvent.CLICK,this._minusAllPoint,false,0,true);
         }
         this.okBtn.isScale9Grid = this.recommendBtn.isScale9Grid = false;
         this.okBtn.width = this.recommendBtn.width = 34;
         this.okBtn.textFilters = this.recommendBtn.textFilters = BaseUtil.getGlowFilter(6824704);
         this.okBtn.disabledTextFilters = this.recommendBtn.disabledTextFilters = BaseUtil.getGlowFilter(2039582);
         this.okBtn.text = CN.COMMON_OK;
         this.recommendBtn.text = CN.CHARACTOR_RECOMMEND_BTN;
         this.okBtn.enabled = this.recommendBtn.enabled = false;
         this.okBtn.addEventListener(MouseEvent.CLICK,this._confirmDistribute,false,0,true);
         this.recommendBtn.addEventListener(MouseEvent.CLICK,this._recommendDistribute,false,0,true);
         this.setToolTip();
      }
      
      private function setCellBtnEnabled() : void
      {
         var _loc3_:CharInfoCell = null;
         this.okBtn.enabled = int(this.pointText.text) != this._ability;
         var _loc1_:int = int(this.cells.length);
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            _loc3_ = this.cells[_loc2_] as CharInfoCell;
            _loc3_.addAllPointBtn.enabled = _loc3_.addPointBtn.enabled = int(this.pointText.text) > 0;
            _loc3_.minusPointBtn.enabled = _loc3_.minusAllPointBtn.enabled = _loc3_.tempPoints > 0;
            _loc2_++;
         }
      }
      
      private function _addPoint(param1:MouseEvent) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         var _loc2_:CharInfoCell = param1.target.parent as CharInfoCell;
         if(int(this.pointText.text) > 0)
         {
            this.distributePoints(_loc2_,1);
         }
      }
      
      public function setAbilityPoint(param1:int) : void
      {
         if(this._ability != param1)
         {
            this.resetData();
            this.setPointData(param1);
         }
      }
      
      public function resetData() : void
      {
         if(this.strengthCell.tempPoints != 0 || this.dexterityCell.tempPoints != 0 || this.intelligenceCell.tempPoints != 0 || this.luckCell.tempPoints != 0 || this._ability != int(this.pointText.text))
         {
            this.setCellPoints(this._value.ap_atk,this._value.ap_def,this._value.ap_dex,this._value.ap_phy);
            this.setPointData(this._value.ability);
         }
      }
      
      private function _confirmDistribute(param1:MouseEvent) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         var _loc2_:CharWindowEvent = new CharWindowEvent(CharWindowEvent.CONFIRM_DISTRIBUTE);
         _loc2_.distributeData = {
            "strength":this.strengthCell.tempPoints,
            "dexterity":this.dexterityCell.tempPoints,
            "intelligence":this.intelligenceCell.tempPoints,
            "luck":this.luckCell.tempPoints
         };
         EventManager.dispatchEvent(_loc2_);
         this.setCellPoints(int(this.strengthCell.mInfoText.text),int(this.dexterityCell.mInfoText.text),int(this.intelligenceCell.mInfoText.text),int(this.luckCell.mInfoText.text));
         this._ability = int(this.pointText.text);
         this.setCellBtnEnabled();
      }
      
      private function _minusPoint(param1:MouseEvent) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         var _loc2_:CharInfoCell = param1.target.parent as CharInfoCell;
         if(int(_loc2_.mInfoText.text) > _loc2_.basePoints)
         {
            this.distributePoints(_loc2_,2);
         }
      }
      
      private function setToolTip() : void
      {
         MToolTipText.createToolTip(stage,this.mPointLabel,CN.CHAR_POINT_TIP);
         MToolTipText.createToolTip(stage,this.okBtn,CN.CHAR_OK_POINT_TIP);
         MToolTipText.createToolTip(stage,this.recommendBtn,CN.CHAR_RECOMMEND_POINT_TIP);
         this.strengthCell.setToolTip(CN.CHAR_FIRST_ATTR_ATTACK_TIP);
         this.dexterityCell.setToolTip(CN.CHAR_FIRST_ATTR_DEFENCE_TIP);
         this.intelligenceCell.setToolTip(CN.CHAR_FIRST_ATTR_DEXTERITY_TIP);
         this.luckCell.setToolTip(CN.CHAR_FIRST_ATTR_STRENGTH_TIP);
      }
      
      private function setCellPoints(param1:int, param2:int, param3:int, param4:int) : void
      {
         this.strengthCell.basePoints = param1;
         this.dexterityCell.basePoints = param2;
         this.intelligenceCell.basePoints = param3;
         this.luckCell.basePoints = param4;
         this.strengthCell.tempPoints = this.dexterityCell.tempPoints = this.intelligenceCell.tempPoints = this.luckCell.tempPoints = 0;
         this.strengthCell.mInfoText.text = param1 + "";
         this.dexterityCell.mInfoText.text = param2 + "";
         this.intelligenceCell.mInfoText.text = param3 + "";
         this.luckCell.mInfoText.text = param4 + "";
      }
      
      public function setData(param1:Object) : void
      {
         if(Boolean(this._value && param1.ap_atk == this._value.ap_atk && param1.ap_def == this._value.ap_def && param1.ap_dex == this._value.ap_dex) && Boolean(param1.ap_phy == this._value.ap_phy) && param1.ability == this._ability)
         {
            return;
         }
         this._value = param1;
         this.setCellPoints(param1.ap_atk,param1.ap_def,param1.ap_dex,param1.ap_phy);
         this.setPointData(param1.ability);
      }
      
      private function setPointData(param1:int) : void
      {
         this._ability = param1;
         if(this._value)
         {
            this._value.ability = param1;
         }
         this.recommendBtn.enabled = param1 > 0;
         this.pointText.text = param1 + "";
         this.setCellBtnEnabled();
      }
      
      private function _addAllPoint(param1:MouseEvent) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         var _loc2_:CharInfoCell = param1.target.parent as CharInfoCell;
         if(int(this.pointText.text) > 0)
         {
            this.distributePoints(_loc2_,0);
         }
      }
      
      private function _minusAllPoint(param1:MouseEvent) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         var _loc2_:CharInfoCell = param1.target.parent as CharInfoCell;
         if(int(_loc2_.mInfoText.text) > _loc2_.basePoints)
         {
            this.distributePoints(_loc2_,3);
         }
      }
      
      private function distributePoints(param1:CharInfoCell, param2:int) : void
      {
         var _loc3_:int = 0;
         switch(param2)
         {
            case 0:
               _loc3_ = int(this.pointText.text);
               break;
            case 1:
               _loc3_ = 1;
               break;
            case 2:
               _loc3_ = -1;
               break;
            case 3:
               _loc3_ = -param1.tempPoints;
         }
         this.pointText.text = int(this.pointText.text) - _loc3_ + "";
         param1.tempPoints += _loc3_;
         param1.mInfoText.text = param1.basePoints + param1.tempPoints + "";
         this.setCellBtnEnabled();
      }
      
      private function _recommendDistribute(param1:MouseEvent) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         this.pointText.text = "0";
         var _loc2_:Object = API.dataCenter.getAutoDistributeData();
         this._recommendPoint = _loc2_;
         this.strengthCell.tempPoints = _loc2_.atk;
         this.dexterityCell.tempPoints = _loc2_.def;
         this.intelligenceCell.tempPoints = _loc2_.bsk;
         this.luckCell.tempPoints = _loc2_.avd;
         this.strengthCell.mInfoText.text = int(this._value.ap_atk) + int(_loc2_.atk) + "";
         this.dexterityCell.mInfoText.text = int(this._value.ap_def) + int(_loc2_.def) + "";
         this.intelligenceCell.mInfoText.text = int(this._value.ap_dex) + int(_loc2_.bsk) + "";
         this.luckCell.mInfoText.text = int(this._value.ap_phy) + int(_loc2_.avd) + "";
         this.setCellBtnEnabled();
      }
   }
}

