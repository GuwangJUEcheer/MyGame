package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.Box;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.events.ShuangxiuWindowEvent;
   import flash.display.Sprite;
   import flash.text.TextField;
   import flash.text.TextFormat;
   
   public class ShuangxiuWindow extends MWindow
   {
      
      private var tf2:TextField;
      
      private var tf3:TextField;
      
      private var background2:Sprite;
      
      private var background3:Sprite;
      
      private var box1:Box;
      
      private var box2:Box;
      
      private var box3:Box;
      
      private var tf1:TextField;
      
      public function ShuangxiuWindow()
      {
         super();
         this.init();
      }
      
      private function newBackgruond() : void
      {
         background = new MWindowSmall_background();
         background.width = 279;
         background.height = 228;
         addChild(background);
         titleTextField = new TextField();
         addChild(titleTextField);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         this.background2 = new MYellow_background();
         this.background2.x = 6;
         this.background2.y = 30;
         this.background2.width = background.width - 12;
         this.background2.height = 192;
         addChild(this.background2);
         this.background3 = new MPane_background();
         this.background3.x = 11;
         this.background3.y = 135;
         this.background3.width = this.background2.width - 10;
         this.background3.height = 83;
         addChild(this.background3);
      }
      
      private function setTextField(param1:TextField, param2:int, param3:int, param4:int, param5:int, param6:Box) : void
      {
         param1.mouseEnabled = param1.selectable = false;
         param1.wordWrap = param1.multiline = true;
         param1.filters = BaseUtil.getGlowFilter();
         param1.x = param2;
         param1.y = param3;
         param1.width = param4;
         param1.height = param1.textHeight + 6;
         param6.addContentChild(param1);
      }
      
      private function newTextField() : void
      {
         this.box1 = new Box();
         this.box1.x = 16;
         this.box1.y = 39;
         this.box1.setSize(250,40);
         addChild(this.box1);
         this.tf1 = new TextField();
         this.tf1.htmlText = CN.SHUANGXIU_WINDOW_SAY1;
         this.setTextField(this.tf1,0,0,250,40,this.box1);
         this.box2 = new Box();
         this.box2.x = 16;
         this.box2.y = 93;
         this.box2.setSize(250,36);
         addChild(this.box2);
         this.tf2 = new TextField();
         this.tf2.htmlText = CN.SHUANGXIU_WINDOW_SAY2;
         this.setTextField(this.tf2,0,0,250,36,this.box2);
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.leading = 4;
         this.box3 = new Box();
         this.box3.x = 16;
         this.box3.y = 145;
         this.box3.setSize(250,76);
         addChild(this.box3);
         this.tf3 = new TextField();
         this.tf3.setTextFormat(_loc1_);
         this.tf3.defaultTextFormat = _loc1_;
         this.tf3.htmlText = CN.SHUANGXIU_WINDOW_SAY3;
         this.setTextField(this.tf3,0,0,250,76,this.box3);
      }
      
      private function __shuangxiuJianjie(param1:String) : void
      {
         UIConfig.isShuangxiupane = false;
         API.ui.content.reverseDisplay(UIConfig.SHUANG_XIU_WINDOW_F);
         if(Boolean(API.ui.content.selectPlayerWindowInShuangxiuWindow) && Boolean(API.ui.content.shuangxiuWindow))
         {
            API.ui.content.shuangxiuWindow.x = API.ui.content.selectPlayerWindowInShuangxiuWindow.x - API.ui.content.shuangxiuWindow.width;
            API.ui.content.shuangxiuWindow.y = API.ui.content.selectPlayerWindowInShuangxiuWindow.y;
         }
      }
      
      private function __kaishiShuangxiu(param1:int) : void
      {
         var _loc2_:ShuangxiuWindowEvent = null;
         if(param1 > 0)
         {
            _loc2_ = new ShuangxiuWindowEvent(ShuangxiuWindowEvent.KAISHI_SHUANGXIU);
            _loc2_.partnerId = param1;
            EventManager.dispatchEvent(_loc2_);
         }
      }
      
      private function init() : void
      {
         this.newBackgruond();
         title = CN.SHUANGXIU_WINDOW_TITLE;
         this.newTextField();
      }
      
      override public function initWindow() : void
      {
         this.setData();
      }
      
      public function setData() : void
      {
         if(API.ui.content.selectPlayerWindowInShuangxiuWindow)
         {
            API.ui.content.selectPlayerWindowInShuangxiuWindow.setMultifunctionalBtnText(CN.SHUANGXIU_WINDOW_TITLE);
            API.ui.content.selectPlayerWindowInShuangxiuWindow.bactHandler(this.__shuangxiuJianjie);
            API.ui.content.selectPlayerWindowInShuangxiuWindow.setCancelBtnText(CN.START_SHUANGXIU);
            API.ui.content.selectPlayerWindowInShuangxiuWindow.bactHandlerRight(this.__kaishiShuangxiu);
         }
      }
   }
}

