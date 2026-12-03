package com.mxw.uifl.controls.huodong.kuafuchongzhi
{
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.common.ui.passtimer.CommonPassTimer;
   import com.mxw.uifl.base.controls.TabButtonBar;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.controls.familly.ProgressView;
   import com.mxw.uifl.controls.marry.MLableInput;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class KuaFuChargeWindow extends UIWindow
   {
      
      public var currPane:Sprite;
      
      private var _myJinQuanLvLabel:MLableInput;
      
      private var flagArr:Array;
      
      private var _tabBar:TabButtonBar;
      
      private var firstPrizePanel:FirstPrizePanel;
      
      private var _paneSkin:DisplayObject;
      
      private var secondPrizePanel:SecondPrizePanel;
      
      private var _timeLabel:CommonPassTimer;
      
      private var ruleExplainPanel:RuleExplainPanel;
      
      private var chargeRankPanel:ChargeRankPanel;
      
      private var _myRankLabel:MLableInput;
      
      private var _myJiFenLabel:MLableInput;
      
      private var dpArr:Array;
      
      private var prizeLingQuPanel:PrizeLingQuPanel;
      
      public function KuaFuChargeWindow()
      {
         super(840,453,true);
      }
      
      private function setTabBar() : void
      {
         this._tabBar = new TabButtonBar(MTabButtonF);
         this._tabBar.x = 30;
         this._tabBar.y = _contentBg.y + UIConfig.BORDER_GAP;
         this._tabBar.buttonSize = [UIConfig.btn_width_five,UIConfig.btn_width_six,UIConfig.btn_width_four,UIConfig.btn_width_four,UIConfig.btn_width_four];
         this._tabBar.dataProvider = this.dpArr;
         addChild(this._tabBar);
         this._tabBar.addEventListener(TabButtonBar.SELECTED_BUTTON,this.__onTabClick);
         this._tabBar.selectedIndex = 0;
      }
      
      private function showSecondPanel() : void
      {
         this.removePanel();
         if(!this.secondPrizePanel)
         {
            this.secondPrizePanel = new SecondPrizePanel();
         }
         this.currPane = this.secondPrizePanel;
         this.addPanel();
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         if(this._timeLabel)
         {
            this._timeLabel.stop();
         }
         this.removePanel();
         while(this.numChildren > 0)
         {
            this.removeChildAt(0);
         }
         super.onCloseBtnClick(param1);
      }
      
      private function showRuleExplainPanel() : void
      {
         this.removePanel();
         if(!this.ruleExplainPanel)
         {
            this.ruleExplainPanel = new RuleExplainPanel();
         }
         this.currPane = this.ruleExplainPanel;
         this.addPanel();
      }
      
      public function updatePrizeLingQuView(param1:Array, param2:Array, param3:Array, param4:Array) : void
      {
         this.removePanel();
         if(!this.prizeLingQuPanel)
         {
            this.prizeLingQuPanel = new PrizeLingQuPanel();
         }
         this.prizeLingQuPanel.updateView(param1,param2,param3,param4);
         this.currPane = this.prizeLingQuPanel;
         this.addPanel();
      }
      
      private function showFirstPanel() : void
      {
         this.removePanel();
         if(!this.firstPrizePanel)
         {
            this.firstPrizePanel = new FirstPrizePanel();
         }
         this.currPane = this.firstPrizePanel;
         this.addPanel();
      }
      
      private function setTab(param1:int) : void
      {
         if(!isDatReady())
         {
            return;
         }
         this.setSelfInfoVisible(true);
         switch(this.flagArr[param1])
         {
            case "tab1":
               KuaFuChargeManager.getInstance().requestChargeRankList();
               break;
            case "tab2":
               this.showRuleExplainPanel();
               break;
            case "tab3":
               KuaFuChargeManager.getInstance().requestPrizeLingQuInfo();
               break;
            case "tab4":
               this.showFirstPanel();
               this.setSelfInfoVisible(false);
               break;
            case "tab5":
               this.showSecondPanel();
               this.setSelfInfoVisible(false);
         }
      }
      
      private function __onTabClick(param1:Event) : void
      {
         this.setTab(this._tabBar.selectedIndex);
      }
      
      override protected function createChildren() : void
      {
         var _loc1_:UISwfMovieClipAgent = new UISwfMovieClipAgent("UISwf_KuaFuCharge_secondPrize",true);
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
      
      private function removePanel() : void
      {
         if(Boolean(this.currPane) && Boolean(this.currPane.parent))
         {
            if(this.currPane is FirstPrizePanel)
            {
               FirstPrizePanel(this.currPane).destroy();
               this.firstPrizePanel = null;
            }
            else if(this.currPane is SecondPrizePanel)
            {
               SecondPrizePanel(this.currPane).destroy();
               this.secondPrizePanel = null;
            }
            else if(this.currPane is ChargeRankPanel)
            {
               ChargeRankPanel(this.currPane).destroy();
               this.chargeRankPanel = null;
            }
            else if(this.currPane is PrizeLingQuPanel)
            {
               PrizeLingQuPanel(this.currPane).destroy();
               this.prizeLingQuPanel = null;
            }
            else if(this.currPane is RuleExplainPanel)
            {
               RuleExplainPanel(this.currPane).destroy();
               this.ruleExplainPanel = null;
            }
            removeChild(this.currPane);
         }
      }
      
      private function onAllLoadComplete(param1:Event) : void
      {
         if(param1)
         {
            ProgressView.hideProgress(this);
            MovieClip(param1.target).removeEventListener(Event.COMPLETE,this.onAllLoadComplete);
         }
         this.initUI();
      }
      
      private function addPanel() : void
      {
         if(this.currPane)
         {
            addChild(this.currPane);
            this.currPane.x = this._paneSkin.x + UIConfig.BORDER_GAP;
            this.currPane.y = this._paneSkin.y + UIConfig.CONTENT_GAP;
         }
      }
      
      public function updateChargeRankView(param1:Array) : void
      {
         this.removePanel();
         if(!this.chargeRankPanel)
         {
            this.chargeRankPanel = new ChargeRankPanel();
         }
         this.chargeRankPanel.updateView(param1);
         this.currPane = this.chargeRankPanel;
         this.addPanel();
      }
      
      private function setSelfInfoVisible(param1:Boolean) : void
      {
         this._myRankLabel.visible = this._myJiFenLabel.visible = this._myJinQuanLvLabel.visible = this._timeLabel.visible = param1;
      }
      
      private function showSelfInfo() : void
      {
         var _loc1_:uint = this._paneSkin.y + this._paneSkin.height - 33;
         this._myRankLabel = new MLableInput();
         this._myRankLabel.title = LangUtil.get("KUAFUCHARGE_MYRANK");
         this._myRankLabel.x = this._paneSkin.x + UIConfig.BORDER_GAP;
         this._myRankLabel.y = _loc1_;
         addChild(this._myRankLabel);
         this._myJiFenLabel = new MLableInput();
         this._myJiFenLabel.title = LangUtil.get("KUAFUCHARGE_MYJIFEN");
         this._myJiFenLabel.x = this._myRankLabel.x + this._myRankLabel.width + 10;
         this._myJiFenLabel.y = this._myRankLabel.y;
         addChild(this._myJiFenLabel);
         this._myJinQuanLvLabel = new MLableInput();
         this._myJinQuanLvLabel.title = LangUtil.get("KUAFUCHARGE_JINQUANLV");
         this._myJinQuanLvLabel.x = this._myJiFenLabel.x + this._myJiFenLabel.width + 10;
         this._myJinQuanLvLabel.y = this._myJiFenLabel.y;
         addChild(this._myJinQuanLvLabel);
         this._timeLabel = new CommonPassTimer(LangUtil.get("KUAFUCHARGE_ENDTIME"),LangUtil.get("KUAFUCHARGE_ENDTIME_OVER"),true);
         this._timeLabel.label.color = UIConfig.UI_RED;
         this._timeLabel.label.align = "left";
         this._timeLabel.label.width = 215;
         this._timeLabel.label.height = 25;
         this._timeLabel.passTime = 6000;
         this._timeLabel.start();
         this._timeLabel.x = this._myJinQuanLvLabel.x + this._myJinQuanLvLabel.width + 30;
         this._timeLabel.y = this._myJinQuanLvLabel.y;
         this._timeLabel.mouseChildren = this._timeLabel.mouseEnabled = false;
         addChild(this._timeLabel);
      }
      
      private function initUI() : void
      {
         this._paneSkin = new MPane_background();
         this._paneSkin.y = _contentBg.y + 25;
         this._paneSkin.x = _contentBg.x + UIConfig.BORDER_GAP;
         this._paneSkin.width = _contentBg.width - UIConfig.BORDER_GAP * 2;
         this._paneSkin.height = _height - this._paneSkin.y - UIConfig.CONTENT_GAP - UIConfig.BORDER_GAP;
         addChild(this._paneSkin);
         this.showSelfInfo();
         title = LangUtil.get("KUAFUCHARGE_TITLE");
         _contentBg.width = _width - UIConfig.CONTENT_GAP * 2;
         _contentBg.height = _height - _contentBg.y - UIConfig.CONTENT_GAP;
         this.dpArr = [LangUtil.get("KUAFUCHARGE_TAB_1"),LangUtil.get("KUAFUCHARGE_TAB_2"),LangUtil.get("KUAFUCHARGE_TAB_3"),LangUtil.get("KUAFUCHARGE_TAB_4"),LangUtil.get("KUAFUCHARGE_TAB_5")];
         this.flagArr = ["tab1","tab2","tab3","tab4","tab5"];
         this.setTabBar();
      }
      
      private function onLoadComplete(param1:Event) : void
      {
         if(param1)
         {
            ProgressView.hideProgress(this);
            MovieClip(param1.target).removeEventListener(Event.COMPLETE,this.onLoadComplete);
         }
         var _loc2_:UISwfMovieClipAgent = new UISwfMovieClipAgent("UISwf_OldPlayerHuiGui_titleBg",true);
         if(_loc2_.content)
         {
            this.onAllLoadComplete(null);
         }
         else
         {
            ProgressView.showProgress(this);
            _loc2_.mcIgnoreLoading.addEventListener(Event.COMPLETE,this.onAllLoadComplete);
         }
      }
   }
}

