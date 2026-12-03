package com.mxw.uifl.controls.prize
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.TabButtonBar;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.events.PrizeWindowEvent;
   import fl.containers.ScrollPane;
   import flash.display.DisplayObject;
   import flash.events.Event;
   
   public class PrizeWindow2 extends UIWindow
   {
      
      private var _xianShiPrizeBtn:MButton3;
      
      private var prizeCompensatoryPane:PrizeCompensatoryPane;
      
      private var prizeOnlinePane:PrizeOnlinePane2;
      
      private var _xinFuBtn:MButton3;
      
      private var prizeActivityPane:PrizeActivityPanel;
      
      private var checkInPane:PrizeCheckInPanel;
      
      private var _tabBar:TabButtonBar;
      
      private var prizeXinFuPane:PrizeXinFuWindow;
      
      private var _paneSkin:DisplayObject;
      
      private var prizeSCPane:PrizeFirstCZWindow;
      
      private var _scrollPane:ScrollPane;
      
      private var _currentTab:int = -1;
      
      public function PrizeWindow2()
      {
         super(500,410,false);
         dats = [];
      }
      
      public function onCzHuodong_updateFCStatus() : void
      {
         if(this.prizeSCPane)
         {
            this.prizeSCPane.updateStatus();
         }
      }
      
      public function onCzHuodong_updateStatus(param1:Object) : void
      {
         if(param1.hasOwnProperty("active") && param1.active == 0)
         {
            this._xianShiPrizeBtn.visible = false;
            this._xinFuBtn.x = this._xianShiPrizeBtn.x;
            if(this._currentTab == 4)
            {
               this.setTab(0);
            }
         }
         else
         {
            this._xianShiPrizeBtn.visible = true;
            this._xinFuBtn.x = this._xianShiPrizeBtn.x + this._xianShiPrizeBtn.width + 1;
            if(this.prizeActivityPane)
            {
               this.prizeActivityPane.onCzHuodong_updateStatus(param1);
            }
         }
         this._scrollPane.update();
      }
      
      public function onCzHuodong_updateData(param1:Object) : void
      {
         this._xianShiPrizeBtn.visible = true;
         this._xinFuBtn.x = this._xianShiPrizeBtn.x + this._xianShiPrizeBtn.width + 1;
         if(this.prizeActivityPane)
         {
            this.prizeActivityPane.onCzHuodong_updateStatus(API.dataCenter.activityPrizes);
         }
         if(this.prizeXinFuPane)
         {
            this.prizeXinFuPane.createCell();
         }
         if(this.prizeSCPane)
         {
            this.prizeSCPane.update();
         }
         this._scrollPane.update();
      }
      
      private function setTab(param1:int) : void
      {
         var _loc2_:PrizeWindowEvent = null;
         if(!isDatReady())
         {
            return;
         }
         this._currentTab = param1;
         switch(param1)
         {
            case 0:
               if(!this.checkInPane)
               {
                  this.checkInPane = new PrizeCheckInPanel();
               }
               this._scrollPane.source = this.checkInPane;
               API.client.requestQueryEverydayGift();
               this.setCheckInData(UIConfig.prizeCheckInData);
               break;
            case 1:
               if(!this.prizeOnlinePane)
               {
                  this.prizeOnlinePane = new PrizeOnlinePane2();
               }
               this._scrollPane.source = this.prizeOnlinePane;
               _loc2_ = new PrizeWindowEvent(PrizeWindowEvent.QUERY_ONLINE_GIFT);
               EventManager.dispatchEvent(_loc2_);
               this.setOnlineData(UIConfig.prizeOnlineData);
               break;
            case 2:
               if(!this.prizeSCPane)
               {
                  this.prizeSCPane = new PrizeFirstCZWindow();
               }
               this.prizeSCPane.update();
               this._scrollPane.source = this.prizeSCPane;
               break;
            case 3:
               if(!this.prizeCompensatoryPane)
               {
                  this.prizeCompensatoryPane = new PrizeCompensatoryPane();
               }
               this._scrollPane.source = this.prizeCompensatoryPane;
               _loc2_ = new PrizeWindowEvent(PrizeWindowEvent.REQUEST_QUERY_ACTIVITY);
               EventManager.dispatchEvent(_loc2_);
               break;
            case 4:
               if(!this.prizeActivityPane)
               {
                  this.prizeActivityPane = new PrizeActivityPanel();
               }
               this._scrollPane.source = this.prizeActivityPane;
               this.prizeActivityPane.onCzHuodong_updateStatus(API.dataCenter.activityPrizes);
               break;
            case 5:
               if(!this.prizeXinFuPane)
               {
                  this.prizeXinFuPane = new PrizeXinFuWindow();
               }
               this._scrollPane.source = this.prizeXinFuPane;
               this.prizeXinFuPane.update();
         }
         this._scrollPane.update();
      }
      
      public function onCheckInUpdate(param1:int, param2:int) : void
      {
         if(this.checkInPane)
         {
            this.checkInPane.updateStatus(param1,param2);
         }
      }
      
      public function changeCheckInTab() : void
      {
         this._tabBar.selectedIndex = 0;
      }
      
      private function __onTabClick(param1:Event) : void
      {
         this.setTab(this._tabBar.selectedIndex);
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         isRespondESCKey = false;
         isDestroy = false;
         title = CN.PRIZE;
         _contentBg = new MYellow_background();
         _contentBg.y = 38;
         _contentBg.x = UIConfig.CONTENT_GAP;
         _contentBg.width = _width - UIConfig.CONTENT_GAP * 2;
         _contentBg.height = _height - _contentBg.y - UIConfig.CONTENT_GAP;
         addChild(_contentBg);
         this._paneSkin = new MPane_background();
         this._paneSkin.y = _contentBg.y + 25;
         this._paneSkin.x = _contentBg.x + UIConfig.BORDER_GAP;
         this._paneSkin.width = _contentBg.width - UIConfig.BORDER_GAP * 2;
         this._paneSkin.height = _height - this._paneSkin.y - UIConfig.CONTENT_GAP - UIConfig.BORDER_GAP;
         addChild(this._paneSkin);
         this._tabBar = new TabButtonBar(MTabButtonF);
         this._tabBar.x = this._paneSkin.x + 3;
         this._tabBar.y = _contentBg.y + UIConfig.BORDER_GAP;
         this._tabBar.buttonSize = [UIConfig.btn_width_four];
         this._tabBar.dataProvider = [LangUtil.get("PRIZE_TAB_BTN_5"),LangUtil.get("PRIZE_TAB_BTN_2"),LangUtil.get("PRIZE_SC_TITTLE"),LangUtil.get("PRIZE_TAB_BTN_3"),LangUtil.get("PRIZE_TAB_BTN_4"),LangUtil.get("PRIZEXINFU_NAME")];
         addChild(this._tabBar);
         this._tabBar.addEventListener(TabButtonBar.SELECTED_BUTTON,this.__onTabClick);
         this._xianShiPrizeBtn = this._tabBar.getItemByIndex(4);
         this._xinFuBtn = this._tabBar.getItemByIndex(5);
         this._scrollPane = new ScrollPane();
         this._scrollPane.move(this._paneSkin.x + UIConfig.CONTENT_GAP,this._paneSkin.y + UIConfig.CONTENT_GAP);
         this._scrollPane.setSize(this._paneSkin.width - UIConfig.CONTENT_GAP * 2,this._paneSkin.height - UIConfig.CONTENT_GAP * 2);
         addChild(this._scrollPane);
         this._scrollPane.horizontalScrollPolicy = "off";
         this._tabBar.selectedIndex = 0;
      }
      
      public function setCheckInData(param1:Object) : void
      {
         if(Boolean(this.checkInPane) && Boolean(param1))
         {
            this.checkInPane.updateStatus(param1.gained,param1.accumulateDays);
         }
      }
      
      public function setOnlineData(param1:Object) : void
      {
         if(this.prizeOnlinePane)
         {
            this.prizeOnlinePane.setData(param1);
         }
      }
      
      public function setLoginDateCount(param1:Object) : void
      {
      }
      
      public function setCompensatoryData(param1:Object) : void
      {
         if(this.prizeCompensatoryPane)
         {
            this.prizeCompensatoryPane.setData(param1);
            this._scrollPane.update();
         }
      }
      
      override public function get height() : Number
      {
         return background.height;
      }
      
      public function changeUpdateXinFuTab() : void
      {
         if(this._xinFuBtn.visible)
         {
            this._tabBar.selectedIndex = 5;
         }
      }
      
      public function onCheckInSucess() : void
      {
         if(this.checkInPane)
         {
            this.checkInPane.onCheckInSucess();
         }
      }
      
      public function changeUpdateActivityTab() : void
      {
         if(this._xianShiPrizeBtn.visible)
         {
            this._tabBar.selectedIndex = 4;
         }
      }
      
      public function changeUpdateHuodongTab() : void
      {
         this._tabBar.selectedIndex = 3;
      }
      
      public function onCzHuodong_updateXfStatus(param1:Object) : void
      {
         if(param1.hasOwnProperty("active") && param1.active == 0)
         {
            this._xinFuBtn.visible = false;
            if(this._currentTab == 5)
            {
               this.setTab(0);
            }
         }
         else
         {
            this._xinFuBtn.visible = true;
            if(this.prizeXinFuPane)
            {
               this.prizeXinFuPane.setData(param1);
            }
         }
      }
      
      public function changeOnlineTab() : void
      {
         this._tabBar.selectedIndex = 1;
      }
      
      public function changeSCTab() : void
      {
         this._tabBar.selectedIndex = 2;
      }
      
      public function changeUpdateLevelTab() : void
      {
      }
      
      public function changeLoginTab(param1:int) : void
      {
         if(param1 != 0)
         {
            if(param1 == 1)
            {
               this._tabBar.selectedIndex = 1;
            }
         }
      }
   }
}

