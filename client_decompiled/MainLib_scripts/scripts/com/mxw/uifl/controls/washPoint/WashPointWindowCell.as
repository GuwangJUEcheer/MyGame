package com.mxw.uifl.controls.washPoint
{
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.events.WashPointWindowEvent;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextFieldAutoSize;
   
   public class WashPointWindowCell extends Sprite
   {
      
      private var background1:Sprite;
      
      public var pointLabel:MLabel;
      
      private var addAllPointBtn:MButton3;
      
      private var basePoints:int;
      
      public var minusAllPointBtn:MButton3;
      
      private var pointText:MLabel;
      
      private var addPointBtn:MButton3;
      
      private var background:Sprite;
      
      private var pointText2:MLabel;
      
      private var _tempPoints:int;
      
      private var minusPointBtn:MButton3;
      
      public function WashPointWindowCell()
      {
         super();
         this.init();
      }
      
      private function _minusAllPoint(param1:MouseEvent) : void
      {
         this._tempPoints = this.basePoints;
         this.setRevertPoints();
      }
      
      private function setBtnEnabled() : void
      {
         this.addAllPointBtn.enabled = this.addPointBtn.enabled = this.tempPoints > 0;
         this.minusPointBtn.enabled = this.minusAllPointBtn.enabled = this.tempPoints < this.basePoints;
      }
      
      private function _addPoint(param1:MouseEvent) : void
      {
         if(this.tempPoints > 0)
         {
            --this._tempPoints;
            this.setRevertPoints();
         }
      }
      
      private function init() : void
      {
         this.newBackground();
         this.newBtn();
         this.newLabel();
         this.pointText.text = "-";
         this.addAllPointBtn.addEventListener(MouseEvent.CLICK,this._addAllPoint,false,0,true);
         this.addPointBtn.addEventListener(MouseEvent.CLICK,this._addPoint,false,0,true);
         this.minusPointBtn.addEventListener(MouseEvent.CLICK,this._minusPoint,false,0,true);
         this.minusAllPointBtn.addEventListener(MouseEvent.CLICK,this._minusAllPoint,false,0,true);
      }
      
      public function get tempPoints() : int
      {
         return this._tempPoints;
      }
      
      private function setBtnXY(param1:MButton3, param2:int, param3:int = 0) : void
      {
         param1.x = param2;
         param1.y = param3;
         addChild(param1);
      }
      
      private function _minusPoint(param1:MouseEvent) : void
      {
         if(this.tempPoints < this.basePoints)
         {
            this._tempPoints += 1;
            this.setRevertPoints();
         }
      }
      
      private function newBtn() : void
      {
         this.addAllPointBtn = new MArrowBtnF();
         this.setBtnXY(this.addAllPointBtn,145);
         this.addPointBtn = new MPlusBtnF();
         this.setBtnXY(this.addPointBtn,167,2);
         this.minusPointBtn = new MMinusBtnF();
         this.setBtnXY(this.minusPointBtn,186,2);
         this.minusAllPointBtn = new MArrowBtnF();
         this.setBtnXY(this.minusAllPointBtn,205);
      }
      
      private function setRevertPoints() : void
      {
         this.pointText.text = this.basePoints - this.tempPoints + "";
         this.pointText2.text = "-" + this.tempPoints;
         this.setBtnEnabled();
         var _loc1_:WashPointWindowEvent = new WashPointWindowEvent(WashPointWindowEvent.SHOW_ALL_REVERT_POINTS);
         dispatchEvent(_loc1_);
      }
      
      private function _addAllPoint(param1:MouseEvent) : void
      {
         this._tempPoints = 0;
         this.setRevertPoints();
      }
      
      private function setLabel(param1:MLabel, param2:int, param3:int, param4:int, param5:int) : void
      {
         param1.adjustContent = false;
         param1.x = param2;
         param1.y = param3;
         param1.width = param4;
         param1.height = param5;
         addChild(param1);
      }
      
      private function newLabel() : void
      {
         this.pointLabel = BaseUtil.getLabel("",UIConfig.UI_ORANGE,true);
         this.pointLabel.align = TextFieldAutoSize.LEFT;
         this.setLabel(this.pointLabel,0,1,50,18);
         this.pointText = BaseUtil.getLabel("",UIConfig.UI_ORANGE,true);
         this.pointText.align = TextFieldAutoSize.LEFT;
         this.setLabel(this.pointText,55,1,40,18);
         this.pointText2 = BaseUtil.getLabel("",UIConfig.UI_ORANGE,true);
         this.pointText2.align = TextFieldAutoSize.CENTER;
         this.setLabel(this.pointText2,100,1,40,18);
      }
      
      public function setData(param1:int) : void
      {
         this.basePoints = param1;
         this._tempPoints = 0;
         this.pointText.text = param1 + "";
         this.pointText2.text = "-0";
         this.setBtnEnabled();
      }
      
      private function newBackground() : void
      {
         this.background = new MTextInput_background();
         this.background.x = 55;
         this.background.y = 0;
         this.background.width = 40;
         this.background.height = 21;
         addChild(this.background);
         this.background1 = new MTextInput_background();
         this.background1.x = 100;
         this.background1.y = 0;
         this.background1.width = 40;
         this.background1.height = 21;
         addChild(this.background1);
      }
   }
}

