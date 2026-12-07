package com.mxw.uifl.controls.washPoint
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.events.WashPointWindowEvent;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   
   public class WashPointConfrimWindow extends MWindow
   {
      
      private var okBtn:MButton3;
      
      private var cancelBtn:MButton3;
      
      private var background2:Sprite;
      
      private var descText2:TextField;
      
      private var line:Sprite;
      
      private var descText:TextField;
      
      public function WashPointConfrimWindow()
      {
         super();
         this.init();
      }
      
      private function newBtn() : void
      {
         this.okBtn = new MButtonF();
         this.okBtn.y = 141;
         this.okBtn.width = UIConfig.btn_width_two;
         this.okBtn.text = CN.COMMON_OK;
         addChild(this.okBtn);
         this.cancelBtn = new MButtonF();
         this.cancelBtn.y = 141;
         this.cancelBtn.width = UIConfig.btn_width_two;
         this.cancelBtn.text = CN.COMMON_CANCEL;
         addChild(this.cancelBtn);
         this.okBtn.isScale9Grid = this.cancelBtn.isScale9Grid = false;
         this.okBtn.x = background.width - this.okBtn.width - this.cancelBtn.width - 50 >> 1;
         this.cancelBtn.x = this.okBtn.x + this.okBtn.width + 50;
         this.okBtn.addEventListener(MouseEvent.CLICK,this.__onOkBtnClick,false,0,true);
         this.cancelBtn.addEventListener(MouseEvent.CLICK,this.__onCancelBtnClick,false,0,true);
      }
      
      private function __onCancelBtnClick(param1:MouseEvent) : void
      {
         var _loc2_:WashPointWindowEvent = new WashPointWindowEvent(WashPointWindowEvent.CANCEL);
         dispatchEvent(_loc2_);
      }
      
      public function setData(param1:int, param2:int, param3:int, param4:int) : void
      {
         this.descText.htmlText = CN.replaceString(CN.WASH_POINT_CONFIRM_TIP,param1,param2,param3,param4);
         var _loc5_:int = param1 + param2 + param3 + param4;
         var _loc6_:int = API.dataCenter.stats.level <= 30 ? 0 : _loc5_;
         this.descText2.htmlText = CN.replaceString(CN.WASH_POINT_CONFIRM_TIP1,_loc5_,_loc6_);
         this.line.y = this.descText.y + this.descText.height + 5;
         this.descText2.y = this.line.y + this.line.height + 5;
         this.background2.height = this.descText2.y + this.descText2.height + 6;
         this.okBtn.y = this.cancelBtn.y = this.background2.y + this.background2.height + 5;
         background.height = this.okBtn.y + this.okBtn.height + 5;
      }
      
      private function newBackground() : void
      {
         background = new MWindowSmall_background();
         background.width = 240;
         background.height = 169;
         addChild(background);
         titleTextField = new TextField();
         addChild(titleTextField);
         this.background2 = new MYellow_background();
         this.background2.x = 6;
         this.background2.y = 30;
         this.background2.width = background.width - 12;
         this.background2.height = 105;
         addChild(this.background2);
         this.line = new LineHPicF();
         this.line.x = 6;
         this.line.y = 65;
         this.line.width = 222;
         this.line.height = 2;
         addChild(this.line);
      }
      
      private function init() : void
      {
         this.newBackground();
         this.newBtn();
         title = CN.WASH_POINT;
         this.descText = new TextField();
         this.descText.x = 11;
         this.descText.y = 35;
         this.descText.textColor = 16777215;
         this.descText.mouseEnabled = this.descText.selectable = false;
         this.descText.wordWrap = this.descText.multiline = true;
         this.descText.width = 219;
         addChild(this.descText);
         this.descText2 = new TextField();
         this.descText2.x = 11;
         this.descText2.y = 76;
         this.descText2.textColor = 65280;
         this.descText2.mouseEnabled = this.descText2.selectable = false;
         this.descText2.wordWrap = this.descText2.multiline = true;
         this.descText2.width = 219;
         addChild(this.descText2);
         this.descText.filters = this.descText2.filters = BaseUtil.getGlowFilter();
         this.descText.autoSize = this.descText2.autoSize = TextFieldAutoSize.LEFT;
      }
      
      private function __onOkBtnClick(param1:MouseEvent) : void
      {
         var _loc2_:WashPointWindowEvent = new WashPointWindowEvent(WashPointWindowEvent.CONFIRM);
         dispatchEvent(_loc2_);
      }
   }
}

