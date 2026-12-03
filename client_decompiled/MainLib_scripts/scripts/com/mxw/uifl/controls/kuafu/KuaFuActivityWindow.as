package com.mxw.uifl.controls.kuafu
{
   import com.mxw.common.API;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.CharacterFullInfo;
   import com.mxw.data.CharacterSimpleInfo;
   import com.mxw.uifl.base.controls.TabButtonBar;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.controls.familly.ProgressView;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class KuaFuActivityWindow extends UIWindow
   {
      
      private var _battleRankPanel:BattleRankPanel;
      
      private var _zhongRenPanel:ZhongRenExamRankPanel;
      
      private var _kuaFuJingJiPanel:KuaFuJingJiPanel;
      
      private var _currenPanel:Sprite;
      
      private var _tabBar:TabButtonBar;
      
      public function KuaFuActivityWindow()
      {
         super(660,424,true);
      }
      
      public function setSimpleCharData(param1:CharacterSimpleInfo) : void
      {
         if(this._tabBar.selectedIndex == 1)
         {
            if(this._kuaFuJingJiPanel)
            {
               this._kuaFuJingJiPanel.setCharData(param1);
            }
         }
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         super.onCloseBtnClick(param1);
         if(this._battleRankPanel)
         {
            this._battleRankPanel.destroy();
         }
         if(this._kuaFuJingJiPanel)
         {
            this._kuaFuJingJiPanel.destroy();
         }
         if(this._zhongRenPanel)
         {
            this._zhongRenPanel.destroy();
         }
      }
      
      private function selectedBtnHandler(param1:Event) : void
      {
         API.ui.content.setDOShow(UIConfig.ZHONGREN_ZHU_WEI_WINDOW,false);
         if(Boolean(this._currenPanel) && Boolean(this._currenPanel.parent))
         {
            removeChild(this._currenPanel);
         }
         switch(this._tabBar.selectedIndex)
         {
            case 0:
               if(!this._battleRankPanel)
               {
                  this._battleRankPanel = new BattleRankPanel();
                  this._battleRankPanel.x = _contentBg.x;
                  this._battleRankPanel.y = this._tabBar.y;
                  this._battleRankPanel.updateLayout(_contentBg.width);
               }
               ProgressView.showProgress(this,62);
               API.client.requestWarPanel_searchChapions();
               addChildAt(this._battleRankPanel,getChildIndex(this._tabBar));
               this._currenPanel = this._battleRankPanel;
               break;
            case 1:
               if(!this._kuaFuJingJiPanel)
               {
                  this._kuaFuJingJiPanel = new KuaFuJingJiPanel();
                  this._kuaFuJingJiPanel.x = _contentBg.x;
                  this._kuaFuJingJiPanel.y = this._tabBar.y + 20;
                  this._kuaFuJingJiPanel.updateLayout(_contentBg.width);
               }
               ProgressView.showProgress(this,62);
               API.client.requestPaiHangHide(0);
               addChildAt(this._kuaFuJingJiPanel,getChildIndex(this._tabBar));
               this._currenPanel = this._kuaFuJingJiPanel;
               break;
            case 2:
               if(!this._zhongRenPanel)
               {
                  this._zhongRenPanel = new ZhongRenExamRankPanel();
                  this._zhongRenPanel.x = _contentBg.x;
                  this._zhongRenPanel.y = this._tabBar.y + 20;
                  this._zhongRenPanel.updateLayout(_contentBg.width);
               }
               ProgressView.showProgress(this,62);
               API.client.requestWarWorldcup_queryMatchResult();
               addChildAt(this._zhongRenPanel,getChildIndex(this._tabBar));
               this._currenPanel = this._zhongRenPanel;
         }
      }
      
      public function onWarWorldCup_updateCupResults(param1:Array) : void
      {
         if(this._zhongRenPanel)
         {
            this._zhongRenPanel.onWarWorldCup_updateCupResults(param1);
         }
      }
      
      public function setKuaFuBattleData(param1:Array) : void
      {
         if(this._battleRankPanel)
         {
            this._battleRankPanel.setData(param1);
         }
      }
      
      public function setCharData(param1:CharacterFullInfo) : void
      {
         if(this._tabBar.selectedIndex == 0)
         {
            if(this._battleRankPanel)
            {
               this._battleRankPanel.setCharData(param1);
            }
         }
         else if(this._tabBar.selectedIndex == 2)
         {
            if(this._zhongRenPanel)
            {
               this._zhongRenPanel.setCharData(param1);
            }
         }
      }
      
      public function changeToTab(param1:int) : void
      {
         this._tabBar.selectedIndex = param1;
         this.selectedBtnHandler(null);
      }
      
      public function setJingJiData(param1:Array) : void
      {
         if(this._kuaFuJingJiPanel)
         {
            this._kuaFuJingJiPanel.setData(param1);
         }
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         title = LangUtil.get("KUAFUACTIVITY_TITLE");
         this._tabBar = new TabButtonBar(MTabButtonF);
         this._tabBar.x = _contentBg.x + 10;
         this._tabBar.y = _contentBg.y + UIConfig.BORDER_GAP;
         var _loc1_:Array = new Array();
         this._tabBar.buttonSize = [108,100,61];
         _loc1_.push(LangUtil.get("KUAFUACTIVITY_BUTTONBAR_NAMES"));
         _loc1_.push(LangUtil.get("KUAFU_JINGJI_BAR_NAME"));
         _loc1_.push(LangUtil.get("ZHONGREN_RANK_NAME"));
         this._tabBar.dataProvider = _loc1_;
         this._tabBar.addEventListener(TabButtonBar.SELECTED_BUTTON,this.selectedBtnHandler,false,0,true);
         addChild(this._tabBar);
         this._tabBar.selectedIndex = 0;
      }
   }
}

