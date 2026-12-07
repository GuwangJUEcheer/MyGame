package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.JobTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.roles.avatar.PortraitHead;
   import com.mxw.uifl.base.controls.Box;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.events.ShuangxiuWindowEvent;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   
   public class YaoqingShuangxiuWindow extends MWindow
   {
      
      private var cancelBtn:MButton3;
      
      private var background2:Sprite;
      
      private var background3:Sprite;
      
      private var selectDatumBtn:MButton3;
      
      private var headIocn:Sprite;
      
      private var menpaiTf:MLabel;
      
      private var levelTf:MLabel;
      
      private var accedeBtn:MButton3;
      
      private var nameTf:MLabel;
      
      private var _value:Object;
      
      private var bangpaiTf:MLabel;
      
      private var sayTf:TextField;
      
      public function YaoqingShuangxiuWindow()
      {
         super();
         this.init();
         this.setMouseEvent();
      }
      
      private function onClickAccedeBtn(param1:MouseEvent) : void
      {
         var _loc2_:ShuangxiuWindowEvent = new ShuangxiuWindowEvent(ShuangxiuWindowEvent.TONGYI_SHUANGXIU);
         _loc2_.partnerId = this._value.id;
         EventManager.dispatchEvent(_loc2_);
         if(this.parent)
         {
            this.parent.removeChild(this);
         }
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         var _loc2_:ShuangxiuWindowEvent = new ShuangxiuWindowEvent(ShuangxiuWindowEvent.QUXIAO_SHUANGXIU);
         _loc2_.partnerId = this._value.id;
         EventManager.dispatchEvent(_loc2_);
         if(this.parent)
         {
            this.parent.removeChild(this);
         }
      }
      
      private function setPic() : void
      {
         var _loc1_:PortraitHead = null;
         while(this.headIocn.numChildren > 1)
         {
            this.headIocn.removeChildAt(this.headIocn.numChildren - 1);
         }
         _loc1_ = new PortraitHead(true,42,42,PortraitHead.TYPE_CHAR);
         _loc1_.skin = this._value.face;
         if(_loc1_)
         {
            _loc1_.x = this.headIocn.width >> 1;
            _loc1_.y = this.headIocn.height >> 1;
            this.headIocn.addChild(_loc1_);
         }
      }
      
      private function init() : void
      {
         this.newBackground();
         this.newBtn();
         title = CN.YAOQING_SHUANGXIU_WINDOW_TITLE;
         this.headIocn = new MGrid_background();
         this.headIocn.x = 13;
         this.headIocn.y = 45;
         addChild(this.headIocn);
         this.nameTf = BaseUtil.getLabel("",16777215,true);
         this.setLabel(this.nameTf,60,42,118,18);
         this.levelTf = BaseUtil.getLabel("",16777215,true);
         this.setLabel(this.levelTf,181,42,84,18);
         this.bangpaiTf = BaseUtil.getLabel("",16777215,true);
         this.setLabel(this.bangpaiTf,60,70,120,18);
         this.menpaiTf = BaseUtil.getLabel("",16777215,true);
         this.setLabel(this.menpaiTf,181,70,84,18);
         var _loc1_:Box = new Box();
         _loc1_.x = 18;
         _loc1_.y = 101;
         _loc1_.setSize(249,69);
         addChild(_loc1_);
         this.sayTf = new TextField();
         this.sayTf.width = 249;
         this.sayTf.wordWrap = this.sayTf.multiline = true;
         this.sayTf.htmlText = CN.YAOQING_SHUANGXIU_WINDOW_SAY;
         this.sayTf.mouseEnabled = this.sayTf.selectable = false;
         this.sayTf.height = this.sayTf.textHeight + 6;
         this.sayTf.filters = BaseUtil.getGlowFilter();
         _loc1_.addContentChild(this.sayTf);
      }
      
      private function onClickCancelBtn(param1:MouseEvent) : void
      {
         this.onCloseBtnClick(null);
      }
      
      private function newBtn() : void
      {
         this.selectDatumBtn = new MButtonF();
         this.selectDatumBtn.width = UIConfig.btn_width_four;
         this.selectDatumBtn.text = CN.TROOP_SHOW_CHAR_INFO_BTN;
         this.selectDatumBtn.x = 25;
         addChild(this.selectDatumBtn);
         this.accedeBtn = new MButtonF();
         this.accedeBtn.width = UIConfig.btn_width_two;
         this.accedeBtn.text = CN.ACCEDE_BTN;
         this.accedeBtn.x = background.width - this.accedeBtn.width >> 1;
         addChild(this.accedeBtn);
         this.cancelBtn = new MButtonF();
         this.cancelBtn.width = UIConfig.btn_width_two;
         this.cancelBtn.text = CN.COMMON_CANCEL;
         this.cancelBtn.x = background.width - this.cancelBtn.width - this.selectDatumBtn.x;
         addChild(this.cancelBtn);
         this.selectDatumBtn.y = this.accedeBtn.y = this.cancelBtn.y = 196;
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
      
      private function setTextColor() : void
      {
         this.sayTf.htmlText = CN.YAOQING_SHUANGXIU_WINDOW_SAY;
      }
      
      private function newBackground() : void
      {
         background = new MWindow_background();
         background.width = 280;
         background.height = 224;
         addChild(background);
         titleTextField = new TextField();
         addChild(titleTextField);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         this.background2 = new MYellow_background();
         this.background2.x = 6;
         this.background2.y = 39;
         this.background2.width = background.width - 12;
         this.background2.height = 151;
         addChild(this.background2);
         this.background3 = new MPane_background();
         this.background3.x = 11;
         this.background3.y = 92;
         this.background3.width = this.background2.width - 10;
         this.background3.height = 90;
         addChild(this.background3);
      }
      
      private function onClickDatumBtn(param1:MouseEvent) : void
      {
         API.ui.clickCharacter(this._value.id);
      }
      
      private function setMouseEvent() : void
      {
         this.selectDatumBtn.addEventListener(MouseEvent.CLICK,this.onClickDatumBtn);
         this.accedeBtn.addEventListener(MouseEvent.CLICK,this.onClickAccedeBtn);
         this.cancelBtn.addEventListener(MouseEvent.CLICK,this.onClickCancelBtn);
      }
      
      public function setData(param1:Object) : void
      {
         if(param1)
         {
            this._value = param1;
            this.setPic();
            this.nameTf.text = CN.NICKNAME + param1.name;
            this.levelTf.text = CN.CHARACTOR_LEVEL + "：" + param1.level;
            this.bangpaiTf.text = CN.CHARACTOR_FAMILY + "：" + param1.guildName;
            this.menpaiTf.text = CN.CHARACTOR_JOB + "：" + JobTool.getJobName(param1.job);
         }
      }
   }
}

