package com.mxw.uifl.controls.huodong.chunjiehuodong
{
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.TabButtonBar;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.controls.familly.ProgressView;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class ChunJieHuoDongWindow extends UIWindow
   {
      
      private var _killDaSheWan:KillDaSheWanPanel;
      
      private var flagArr:Array;
      
      private var _tabBar:TabButtonBar;
      
      private var _doubleCard:DoubleCardPanel;
      
      private var _chunJieQianDao:QianDaoPanel;
      
      private var _siQingManMan:SiQingManManPanel;
      
      private var _paneSkin:DisplayObject;
      
      private var dpArr:Array;
      
      public var currPane:Sprite;
      
      public function ChunJieHuoDongWindow()
      {
         super(524,404,true);
      }
      
      private function setTabBar() : void
      {
         this._tabBar = new TabButtonBar(MTabButtonF);
         this._tabBar.x = 30;
         this._tabBar.y = _contentBg.y + UIConfig.BORDER_GAP;
         this._tabBar.buttonSize = [UIConfig.btn_width_four,UIConfig.btn_width_seven,UIConfig.btn_width_four,UIConfig.btn_width_four];
         this._tabBar.dataProvider = this.dpArr;
         addChild(this._tabBar);
         this._tabBar.addEventListener(TabButtonBar.SELECTED_BUTTON,this.__onTabClick);
         this._tabBar.selectedIndex = 0;
      }
      
      public function updateQianDao() : void
      {
         if(this._chunJieQianDao)
         {
            this._chunJieQianDao.qianDaoNow();
         }
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         this.destroy();
         super.onCloseBtnClick(param1);
      }
      
      public function destroy() : void
      {
         if(this._chunJieQianDao)
         {
            this._chunJieQianDao.destroy();
         }
         if(this._killDaSheWan)
         {
            this._killDaSheWan.destroy();
         }
         if(this._doubleCard)
         {
            this._doubleCard.destroy();
         }
         if(this._siQingManMan)
         {
            this._siQingManMan.destroy();
         }
      }
      
      private function __onTabClick(param1:Event) : void
      {
         this.setTab(this._tabBar.selectedIndex);
      }
      
      private function setTab(param1:int) : void
      {
         if(!isDatReady())
         {
            return;
         }
         switch(this.flagArr[param1])
         {
            case "qiandao":
               ChunJieHuoDongManager.getInstance().requestQianDaoInfo();
               break;
            case "dashewan":
               ChunJieHuoDongManager.getInstance().requestGetKillDaSheWanList();
               break;
            case "shuangbei":
               ChunJieHuoDongManager.getInstance().requestGetMultigainCardInfo();
               break;
            case "siqing":
               ChunJieHuoDongManager.getInstance().requestSiQingManManInfo();
         }
      }
      
      public function updateDaSheWanPanelView(param1:Array, param2:int) : void
      {
         if(Boolean(this.currPane) && Boolean(this.currPane.parent))
         {
            removeChild(this.currPane);
         }
         if(!this._killDaSheWan)
         {
            this._killDaSheWan = new KillDaSheWanPanel(param1,param2);
         }
         else
         {
            this._killDaSheWan.updateSelfInfo(param1,param2);
            this._killDaSheWan.updateRankList(param1);
         }
         this.currPane = this._killDaSheWan;
         this.addPanel();
      }
      
      override protected function createChildren() : void
      {
         title = LangUtil.get("CHUNJIEHUODONG_TITLE");
         _contentBg.width = _width - UIConfig.CONTENT_GAP * 2;
         _contentBg.height = _height - _contentBg.y - UIConfig.CONTENT_GAP;
         var _loc1_:UISwfMovieClipAgent = new UISwfMovieClipAgent("UISwf_ChunJieHuoDong_ranktitle",true);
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
      
      public function updateQianDaoPanelView(param1:Number, param2:Array, param3:Number, param4:Number, param5:Number, param6:Boolean) : void
      {
         if(Boolean(this.currPane) && Boolean(this.currPane.parent))
         {
            removeChild(this.currPane);
         }
         if(!this._chunJieQianDao)
         {
            this._chunJieQianDao = new QianDaoPanel(param1,param2,param3,param4,param5,param6);
         }
         else
         {
            this._chunJieQianDao.updateView(param1,param2,param3,param4,param5,param6);
         }
         this.currPane = this._chunJieQianDao;
         this.addPanel();
      }
      
      public function updateSiQingManManPanelView(param1:int) : void
      {
         if(Boolean(this.currPane) && Boolean(this.currPane.parent))
         {
            removeChild(this.currPane);
         }
         if(!this._siQingManMan)
         {
            this._siQingManMan = new SiQingManManPanel(param1);
         }
         else
         {
            this._siQingManMan.updateInfo(param1);
         }
         this.currPane = this._siQingManMan;
         this.addPanel();
      }
      
      private function initUI() : void
      {
         this._paneSkin = new MPane_background();
         this._paneSkin.y = _contentBg.y + 25;
         this._paneSkin.x = _contentBg.x + UIConfig.BORDER_GAP;
         this._paneSkin.width = _contentBg.width - UIConfig.BORDER_GAP * 2;
         this._paneSkin.height = _height - this._paneSkin.y - UIConfig.CONTENT_GAP - UIConfig.BORDER_GAP;
         addChild(this._paneSkin);
         this.dpArr = [LangUtil.get("CHUNJIEHUODONG_TAB_1"),LangUtil.get("CHUNJIEHUODONG_TAB_2"),LangUtil.get("CHUNJIEHUODONG_TAB_3"),LangUtil.get("CHUNJIEHUODONG_TAB_4")];
         this.flagArr = ["qiandao","dashewan","shuangbei","siqing"];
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
            _loc2_.mcIgnoreLoading.addEventListener(Event.COMPLETE,this.onAllLoadComplete);
         }
      }
      
      public function updateDoubleCardPanelView(param1:int, param2:int) : void
      {
         if(Boolean(this.currPane) && Boolean(this.currPane.parent))
         {
            removeChild(this.currPane);
         }
         if(!this._doubleCard)
         {
            this._doubleCard = new DoubleCardPanel(param1,param2);
         }
         else
         {
            this._doubleCard.updateInfo(param1,param1,param2);
         }
         this.currPane = this._doubleCard;
         this.addPanel();
      }
   }
}

