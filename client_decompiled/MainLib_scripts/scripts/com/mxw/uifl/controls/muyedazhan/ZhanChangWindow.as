package com.mxw.uifl.controls.muyedazhan
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.controls.familly.ProgressView;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.system.ApplicationDomain;
   
   public class ZhanChangWindow extends UIWindow
   {
      
      private static const ENTERNUM:int = 100;
      
      private var _rightBg:Sprite;
      
      private var _enterBtn:MButton3;
      
      private var _hRightLine:Sprite;
      
      private var _leftBg:Sprite;
      
      private var _renShuCnt:int;
      
      private var _shouMingBtn:MButton3;
      
      private var _currRenShu:MGlowLabel;
      
      private var _upBg:Sprite;
      
      private var _muyeManager:MuYeDaZhanManager = MuYeDaZhanManager.getInstance();
      
      private var _hLeftLine:Sprite;
      
      private var _hongRenShu:TextArea2;
      
      private var _lanRenShu:TextArea2;
      
      private var _lanIcon:Sprite;
      
      private var _windowBg:Sprite;
      
      private var _rongYuShopBtn:MButton3;
      
      private var _hongIcon:Sprite;
      
      private var _vsIcon:Sprite;
      
      public function ZhanChangWindow()
      {
         super(480,342,true);
         title = LangUtil.get("MUYEBATTLE_TITLE");
      }
      
      private function updateTextInfo() : void
      {
         this._renShuCnt = this._muyeManager.team1Num + this._muyeManager.team2Num;
         if(this._renShuCnt < 0)
         {
            this._renShuCnt = 0;
         }
         this._currRenShu.htmlText = CN.replaceString(LangUtil.get("MUYEBATTLE_RENSHU"),this._renShuCnt);
         var _loc1_:int = this._muyeManager.team1Num;
         var _loc2_:int = this._muyeManager.team1JiFen;
         if(_loc1_ < 0)
         {
            _loc1_ = 0;
         }
         if(_loc2_ < 0)
         {
            _loc2_ = 0;
         }
         this._hongRenShu.htmlText = CN.replaceString(LangUtil.get("MUYEBATTLE_TEAM_1"),_loc1_,_loc2_);
         var _loc3_:int = this._muyeManager.team2Num;
         var _loc4_:int = this._muyeManager.team2JiFen;
         if(_loc3_ < 0)
         {
            _loc3_ = 0;
         }
         if(_loc4_ < 0)
         {
            _loc4_ = 0;
         }
         this._lanRenShu.htmlText = CN.replaceString(LangUtil.get("MUYEBATTLE_TEAM_2"),_loc3_,_loc4_);
      }
      
      private function enterHandler(param1:MouseEvent) : void
      {
         if(this._muyeManager.isInMuYeDaZhan)
         {
            API.ui.addNotice(LangUtil.get("MUYEBATTLE_TISHI_1"));
            return;
         }
         if(this._renShuCnt >= ENTERNUM)
         {
            API.ui.addNotice(LangUtil.get("MUYEBATTLE_SHANGXIAN_MAP"));
            return;
         }
         this._muyeManager.requestEnterZhanChang();
      }
      
      override protected function createChildren() : void
      {
         this._enterBtn = new MButtonF();
         this._enterBtn.width = UIConfig.btn_width_four;
         this._enterBtn.text = LangUtil.get("MUYEBATTLE_ENTER_BTN");
         this._enterBtn.y = _height - 30;
         this._enterBtn.x = _width / 2 - this._enterBtn.width / 2;
         addChild(this._enterBtn);
         this._enterBtn.addEventListener(MouseEvent.CLICK,this.enterHandler,false,0,true);
         this._shouMingBtn = new MButtonF();
         this._shouMingBtn.width = UIConfig.btn_width_four;
         this._shouMingBtn.text = LangUtil.get("MUYEBATTLE_RULE_BTN");
         this._shouMingBtn.y = _height - 30;
         this._shouMingBtn.x = this._enterBtn.x - 100;
         addChild(this._shouMingBtn);
         this._shouMingBtn.addEventListener(MouseEvent.CLICK,this.ruleHandler,false,0,true);
         this._rongYuShopBtn = new MButtonF();
         this._rongYuShopBtn.width = UIConfig.btn_width_four;
         this._rongYuShopBtn.text = LangUtil.get("MUYEBATTLE_RONGYU_SHOP_BTN");
         this._rongYuShopBtn.y = _height - 30;
         this._rongYuShopBtn.x = this._enterBtn.x + 100;
         addChild(this._rongYuShopBtn);
         this._rongYuShopBtn.addEventListener(MouseEvent.CLICK,this.rongYuShopHandler,false,0,true);
         var _loc1_:UISwfMovieClipAgent = new UISwfMovieClipAgent("UISwf_MuYeBattle_bg",true);
         if(_loc1_.content)
         {
            this.onLoadComplete(null);
         }
         else
         {
            ProgressView.showProgress(this);
            _loc1_.mcIgnoreLoading.addEventListener(Event.COMPLETE,this.onLoadComplete);
         }
      }
      
      override protected function drawWindowLayout() : void
      {
         super.drawWindowLayout();
         _contentBg.width = _width - UIConfig.CONTENT_GAP * 2 - 2;
         _contentBg.height = _height - 72;
      }
      
      private function onLoadComplete(param1:Event) : void
      {
         if(param1)
         {
            ProgressView.hideProgress(this);
            MovieClip(param1.target).removeEventListener(Event.COMPLETE,this.onLoadComplete);
         }
         this._windowBg = new UISwfMovieClipAgent("UISwf_MuYeBattle_bg",true).mcIgnoreLoading;
         this._windowBg.y = 42;
         this._windowBg.x = UIConfig.CONTENT_GAP + 4;
         addChild(this._windowBg);
         this._windowBg.mouseChildren = this._windowBg.mouseEnabled = false;
         var _loc2_:UISwfMovieClipAgent = new UISwfMovieClipAgent("UISwf_PvpUI_GongGaoSkin",true);
         if(_loc2_.content)
         {
            this.upBgLoadComplete(null);
         }
         else
         {
            ProgressView.showProgress(this);
            _loc2_.mcIgnoreLoading.addEventListener(Event.COMPLETE,this.upBgLoadComplete);
         }
      }
      
      private function rongYuShopHandler(param1:MouseEvent) : void
      {
         if(this._muyeManager.isInMuYeDaZhan)
         {
            API.ui.addNotice(LangUtil.get("MUYEBATTLE_TISHI_1"));
            return;
         }
         this._muyeManager.openRongYuShop();
      }
      
      private function upBgLoadComplete(param1:Event) : void
      {
         if(param1)
         {
            ProgressView.hideProgress(this);
            MovieClip(param1.target).removeEventListener(Event.COMPLETE,this.upBgLoadComplete);
         }
         var _loc2_:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_PvpUI_GongGaoSkin") as Class;
         this._upBg = new _loc2_() as Sprite;
         this._upBg.width = this._windowBg.width - UIConfig.CONTENT_GAP * 2;
         this._upBg.height = 30;
         this._upBg.y = UIConfig.BORDER_GAP;
         this._upBg.x = UIConfig.CONTENT_GAP;
         this._windowBg.addChild(this._upBg);
         var _loc3_:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_PvpUI_PaneSkin") as Class;
         this._leftBg = new _loc3_() as Sprite;
         this._leftBg.width = 163;
         this._leftBg.height = 193;
         this._leftBg.y = 50 + UIConfig.BORDER_GAP * 2;
         this._leftBg.x = UIConfig.CONTENT_GAP;
         this._windowBg.addChild(this._leftBg);
         this._hongIcon = new UISwfMovieClipAgent("UISwf_MuYeBattle_hong",true).mcIgnoreLoading;
         this._hongIcon.x = this._hongIcon.y = 2;
         this._leftBg.addChild(this._hongIcon);
         this._hLeftLine = new UISwfMovieClipAgent("UISwf_PvpUI_Line",true).mcIgnoreLoading;
         this._hLeftLine.width = 159;
         this._hLeftLine.x = 2;
         this._hLeftLine.y = this._hongIcon.height + this._hongIcon.y + 2;
         this._leftBg.addChild(this._hLeftLine);
         this._vsIcon = new UISwfMovieClipAgent("UISwf_MuYeBattle_vs",true).mcIgnoreLoading;
         this._vsIcon.x = this._leftBg.width + this._leftBg.x + UIConfig.TEXT_GAP;
         this._vsIcon.y = this._leftBg.y + 40;
         this._windowBg.addChild(this._vsIcon);
         this._rightBg = new _loc3_() as Sprite;
         this._rightBg.width = 163;
         this._rightBg.height = 193;
         this._rightBg.y = 50 + UIConfig.BORDER_GAP * 2;
         this._rightBg.x = this._vsIcon.x + this._vsIcon.width + UIConfig.TEXT_GAP;
         this._windowBg.addChild(this._rightBg);
         this._lanIcon = new UISwfMovieClipAgent("UISwf_MuYeBattle_lan",true).mcIgnoreLoading;
         this._lanIcon.x = this._lanIcon.y = 2;
         this._rightBg.addChild(this._lanIcon);
         this._hRightLine = new UISwfMovieClipAgent("UISwf_PvpUI_Line",true).mcIgnoreLoading;
         this._hRightLine.width = 159;
         this._hRightLine.x = 2;
         this._hRightLine.y = this._lanIcon.height + this._lanIcon.y + 2;
         this._rightBg.addChild(this._hRightLine);
         this._currRenShu = new MGlowLabel();
         this._currRenShu.setSize(150,25);
         this._currRenShu.setPosition(_width / 2 - this._currRenShu.width / 2,18);
         this._currRenShu.color = UIConfig.UI_YELLOW;
         this._currRenShu.htmlText = "";
         this._currRenShu.fontSize = 12;
         this._windowBg.addChild(this._currRenShu);
         this._hongRenShu = new TextArea2();
         this._hongRenShu.setSize(150,100);
         this._hongRenShu.setPosition(this._hLeftLine.x + 35,this._hLeftLine.y + 10);
         this._hongRenShu.htmlText = "";
         this._leftBg.addChild(this._hongRenShu);
         this._lanRenShu = new TextArea2();
         this._lanRenShu.setSize(150,100);
         this._lanRenShu.setPosition(this._hRightLine.x + 35,this._hRightLine.y + 10);
         this._lanRenShu.htmlText = "";
         this._rightBg.addChild(this._lanRenShu);
         this.updateTextInfo();
      }
      
      private function ruleHandler(param1:MouseEvent) : void
      {
         this._muyeManager.showMuYeZhanRuleWindow();
      }
   }
}

