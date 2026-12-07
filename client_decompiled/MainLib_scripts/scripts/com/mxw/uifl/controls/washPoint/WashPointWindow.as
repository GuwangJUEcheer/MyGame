package com.mxw.uifl.controls.washPoint
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtilUI;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.api.IWashPointWindow;
   import com.mxw.uifl.base.controls.Box;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.events.WashPointWindowEvent;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   
   public class WashPointWindow extends MWindow implements IWashPointWindow
   {
      
      private var cancelBtn:MButton3;
      
      private var cell0:WashPointWindowCell;
      
      private var cell1:WashPointWindowCell;
      
      private var cell2:WashPointWindowCell;
      
      private var cell3:WashPointWindowCell;
      
      public var chargeLevel:int;
      
      private var background2:Sprite;
      
      private var background3:Sprite;
      
      private var pointLabel:MLabel;
      
      private var washPointConfrimWindow:WashPointConfrimWindow;
      
      private var _apPhy:int = -1;
      
      private var _dangQianProps:DisplayObject;
      
      private var _apDef:int = -1;
      
      private var cells:Array;
      
      public var needItemId:int;
      
      private var pointText:MLabel;
      
      private var descText:TextField;
      
      private var okBtn:MButton3;
      
      private var tipText:MLabel;
      
      private var _apDex:int = -1;
      
      private var _apAtk:int = -1;
      
      private var descBox:Box;
      
      public function WashPointWindow()
      {
         super();
         this.init();
      }
      
      private function __showAllRevertPoints(param1:WashPointWindowEvent) : void
      {
         var _loc2_:int = this.getTotalRevertPoints();
         this.pointText.text = _loc2_ + "";
         this.okBtn.enabled = _loc2_ > 0;
      }
      
      private function getTotalRevertPoints() : int
      {
         var _loc1_:int = 0;
         var _loc2_:WashPointWindowCell = null;
         for each(_loc2_ in this.cells)
         {
            _loc1_ += _loc2_.tempPoints;
         }
         return _loc1_;
      }
      
      private function init() : void
      {
         this.newBackground();
         this.newBtn();
         this.newCell();
         title = CN.WASH_POINT;
         this._dangQianProps = BaseUtil.getLabel2(LangUtilUI.get("UI_16"),102);
         this._dangQianProps.x = 88;
         this._dangQianProps.y = 123;
         addChild(this._dangQianProps);
         var _loc1_:Object = ImgUtil.getImg(ImgType.Etc,"XiDian");
         this.chargeLevel = int(ObjectAccessor.getFromObject(_loc1_,["chargeLevel"]));
         this.needItemId = int(ObjectAccessor.getFromObject(_loc1_,["needItemId"]));
         this.descBox = new Box();
         this.descBox.x = 11;
         this.descBox.y = 44;
         this.descBox.setSize(260,67);
         addChild(this.descBox);
         this.descText = new TextField();
         this.descText.mouseEnabled = this.descText.selectable = false;
         this.descText.wordWrap = this.descText.multiline = true;
         this.descText.width = 260;
         this.descText.filters = BaseUtil.getGlowFilter();
         this.descText.autoSize = TextFieldAutoSize.LEFT;
         this.descText.textColor = 16777215;
         this.descText.htmlText = CN.replaceString(CN.WASH_POINT_DESC,this.chargeLevel,this.chargeLevel);
         this.descText.height = this.descText.textHeight + 6;
         this.descBox.addContentChild(this.descText);
         this.tipText = BaseUtil.getLabel(CN.WASH_POINT_TIP,UIConfig.UI_BLUE);
         this.tipText.adjustContent = false;
         this.tipText.x = 13;
         this.tipText.y = 240;
         this.tipText.width = 248;
         this.tipText.height = 18;
         addChild(this.tipText);
         this.pointLabel = BaseUtil.getLabel(CN.WASH_POINT_GET_LABEL,UIConfig.UI_BLUE);
         this.pointLabel.adjustContent = false;
         this.pointLabel.x = 13;
         this.pointLabel.y = 260;
         this.pointLabel.width = 128;
         this.pointLabel.height = 18;
         addChild(this.pointLabel);
         this.pointText = BaseUtil.getLabel("0",UIConfig.UI_WHITE);
         this.pointText.adjustContent = false;
         this.pointText.x = 135;
         this.pointText.y = 260;
         this.pointText.width = 60;
         this.pointText.height = 18;
         addChild(this.pointText);
      }
      
      private function newCell() : void
      {
         var _loc1_:WashPointWindowCell = null;
         this.cell0 = new WashPointWindowCell();
         this.cell0.x = 20;
         this.cell0.y = 147;
         addChild(this.cell0);
         this.cell1 = new WashPointWindowCell();
         this.cell1.x = 20;
         this.cell1.y = 170;
         addChild(this.cell1);
         this.cell2 = new WashPointWindowCell();
         this.cell2.x = 20;
         this.cell2.y = 193;
         addChild(this.cell2);
         this.cell3 = new WashPointWindowCell();
         this.cell3.x = 20;
         this.cell3.y = 216;
         addChild(this.cell3);
         this.cell0.pointLabel.text = CN.CHAR_FIRST_ATTR_ATTACK;
         this.cell1.pointLabel.text = CN.CHAR_FIRST_ATTR_DEFENCE;
         this.cell2.pointLabel.text = CN.CHAR_FIRST_ATTR_DEXTERITY;
         this.cell3.pointLabel.text = CN.CHAR_FIRST_ATTR_STRENGTH;
         this.cells = [this.cell0,this.cell1,this.cell2,this.cell3];
         for each(_loc1_ in this.cells)
         {
            _loc1_.minusAllPointBtn.selected = true;
            _loc1_.addEventListener(WashPointWindowEvent.SHOW_ALL_REVERT_POINTS,this.__showAllRevertPoints,false,0,true);
         }
      }
      
      private function newBtn() : void
      {
         this.okBtn = new MButtonF();
         this.okBtn.width = UIConfig.btn_width_four;
         this.okBtn.text = CN.WASH_POINT_BTN_START;
         this.okBtn.y = 296;
         addChild(this.okBtn);
         this.cancelBtn = new MButtonF();
         this.cancelBtn.width = UIConfig.btn_width_four;
         this.cancelBtn.text = CN.WASH_POINT_BTN_CANCEL;
         this.cancelBtn.y = 296;
         addChild(this.cancelBtn);
         this.okBtn.enabled = false;
         this.okBtn.isScale9Grid = this.cancelBtn.isScale9Grid = false;
         this.okBtn.x = background.width - this.okBtn.width - this.cancelBtn.width - 50 >> 1;
         this.cancelBtn.x = this.okBtn.x + this.okBtn.width + 50;
         this.okBtn.addEventListener(MouseEvent.CLICK,this.__onOkClick,false,0,true);
         this.cancelBtn.addEventListener(MouseEvent.CLICK,this.__onCancelClick,false,0,true);
      }
      
      override public function initWindow() : void
      {
         var _loc1_:Object = API.dataCenter.stats;
         this.setData(_loc1_.ap_ATK,_loc1_.ap_DEF,_loc1_.ap_DEX,_loc1_.ap_PHY);
      }
      
      public function setData(param1:int, param2:int, param3:int, param4:int) : void
      {
         var _loc6_:int = 0;
         var _loc5_:Boolean = false;
         if(this._apAtk != param1)
         {
            this.cell0.setData(param1);
            this._apAtk = param1;
            _loc5_ = true;
         }
         if(this._apDef != param2)
         {
            this.cell1.setData(param2);
            this._apDef = param2;
            _loc5_ = true;
         }
         if(this._apDex != param3)
         {
            this.cell2.setData(param3);
            this._apDex = param3;
            _loc5_ = true;
         }
         if(this._apPhy != param4)
         {
            this.cell3.setData(param4);
            this._apPhy = param4;
            _loc5_ = true;
         }
         if(_loc5_)
         {
            _loc6_ = this.getTotalRevertPoints();
            this.pointText.text = _loc6_ > 0 ? _loc6_.toString() : "0";
         }
      }
      
      private function __onOkClick(param1:MouseEvent) : void
      {
         this.washPointConfrimWindow = new WashPointConfrimWindow();
         this.washPointConfrimWindow.setData(this.cell0.tempPoints,this.cell1.tempPoints,this.cell2.tempPoints,this.cell3.tempPoints);
         this.washPointConfrimWindow.addEventListener(WashPointWindowEvent.CONFIRM,this.__confirm,false,0,true);
         this.washPointConfrimWindow.addEventListener(WashPointWindowEvent.CANCEL,this.__cancel,false,0,true);
         PopUpMananger.centerWindow(this.washPointConfrimWindow,true);
      }
      
      private function __cancel(param1:WashPointWindowEvent = null) : void
      {
         if(this.washPointConfrimWindow)
         {
            PopUpMananger.removeWindow(this.washPointConfrimWindow);
         }
         this.washPointConfrimWindow = null;
      }
      
      private function newBackground() : void
      {
         var _loc1_:Sprite = null;
         var _loc2_:Sprite = null;
         var _loc3_:Sprite = null;
         var _loc4_:Sprite = null;
         background = new MWindow_background();
         background.width = 275;
         background.height = 324;
         addChild(background);
         titleTextField = new TextField();
         addChild(titleTextField);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         this.background2 = new MYellow_background();
         this.background2.x = 6;
         this.background2.y = 39;
         this.background2.width = background.width - 12;
         this.background2.height = 251;
         addChild(this.background2);
         this.background3 = new MPane_background();
         this.background3.x = 11;
         this.background3.y = 139;
         this.background3.width = this.background2.width - 10;
         this.background3.height = 146;
         addChild(this.background3);
         _loc1_ = new UISwfMovieClipAgent("UISwf_CharAttributeIcon_left",true).mcIgnoreLoading;
         _loc1_.x = 40;
         _loc1_.y = 125;
         addChild(_loc1_);
         _loc2_ = new UISwfMovieClipAgent("UISwf_CharAttributeIcon_right",true).mcIgnoreLoading;
         _loc2_.x = 209;
         _loc2_.y = 125;
         addChild(_loc2_);
         _loc3_ = new MTextInput_background();
         _loc3_.x = 135;
         _loc3_.y = 260;
         _loc3_.width = 60;
         _loc3_.height = 21;
         addChild(_loc3_);
         _loc4_ = new LineHPicF();
         _loc4_.x = 8;
         _loc4_.y = 116;
         _loc4_.width = 258;
         _loc4_.height = 2;
         addChild(_loc4_);
      }
      
      private function __confirm(param1:WashPointWindowEvent) : void
      {
         if(API.dataCenter.stats.level > this.chargeLevel)
         {
            if(API.dataCenter.isBagExistItem(this.needItemId) < this.getTotalRevertPoints())
            {
               API.ui.addNotice(CN.WASH_POINT_TIP_XI_SUI_DAN_SHORTAGE);
               return;
            }
         }
         var _loc2_:WashPointWindowEvent = new WashPointWindowEvent(WashPointWindowEvent.CONFIRM);
         _loc2_.apAtk = this.cell0.tempPoints;
         _loc2_.apDef = this.cell1.tempPoints;
         _loc2_.apDex = this.cell2.tempPoints;
         _loc2_.apPhy = this.cell3.tempPoints;
         EventManager.dispatchEvent(_loc2_);
         this.__cancel();
      }
      
      private function __onCancelClick(param1:MouseEvent) : void
      {
         onCloseBtnClick(param1);
      }
   }
}

