package com.mxw.uifl.controls.activityoldplayer
{
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.TabButtonBar;
   import com.mxw.uifl.base.controls.UIWindow;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   
   public class OldPlayerActivityWindow extends UIWindow
   {
      
      private var oldPlayerManger:OldPlayerActivityManager = OldPlayerActivityManager.getInstance();
      
      private var flagArr:Array;
      
      private var _tabBar:TabButtonBar;
      
      public var chongZhiPane:ChongZhiHaoLiPane;
      
      private var _paneSkin:DisplayObject;
      
      public var haoYouDuoDuo:HaoYouDuoDuoPane;
      
      public var huiGuiQianDao:MeiRiQianDaoPane;
      
      public var huanYingHuiJia:HuanYingHuiJiaPane;
      
      private var dpArr:Array;
      
      public var currPane:Sprite;
      
      public function OldPlayerActivityWindow()
      {
         super(446,410,true);
         dats = [];
      }
      
      public function resetTab() : void
      {
         removeChild(this._tabBar);
         this.dpArr.shift();
         this.flagArr.shift();
         this.setTabBar();
      }
      
      private function setTabBar() : void
      {
         this._tabBar = new TabButtonBar(MTabButtonF);
         this._tabBar.x = 30;
         this._tabBar.y = _contentBg.y + UIConfig.BORDER_GAP;
         this._tabBar.buttonSize = [UIConfig.btn_width_four];
         this._tabBar.dataProvider = this.dpArr;
         addChild(this._tabBar);
         this._tabBar.addEventListener(TabButtonBar.SELECTED_BUTTON,this.__onTabClick);
         this._tabBar.selectedIndex = 0;
      }
      
      private function setTab(param1:int) : void
      {
         if(!isDatReady())
         {
            return;
         }
         if(this.currPane)
         {
            removeChild(this.currPane);
            this.currPane = null;
         }
         switch(this.flagArr[param1])
         {
            case "qiandao":
               if(!this.huiGuiQianDao)
               {
                  this.huiGuiQianDao = new MeiRiQianDaoPane();
               }
               this.currPane = this.huiGuiQianDao;
               this.oldPlayerManger.requestHuiGuiQianDaoGift(0);
               break;
            case "huijia":
               if(!this.huanYingHuiJia)
               {
                  this.huanYingHuiJia = new HuanYingHuiJiaPane();
               }
               this.currPane = this.huanYingHuiJia;
               break;
            case "haoyou":
               if(!this.haoYouDuoDuo)
               {
                  this.haoYouDuoDuo = new HaoYouDuoDuoPane();
               }
               this.oldPlayerManger.requestHaoYouDuoDuoGift(0);
               this.currPane = this.haoYouDuoDuo;
               break;
            case "chongzhi":
               if(!this.chongZhiPane)
               {
                  this.chongZhiPane = new ChongZhiHaoLiPane();
               }
               this.currPane = this.chongZhiPane;
         }
         if(this.currPane)
         {
            addChild(this.currPane);
            this.currPane.x = this._paneSkin.x + 3;
            this.currPane.y = this._paneSkin.y + UIConfig.BORDER_GAP;
         }
      }
      
      override protected function createChildren() : void
      {
         title = LangUtil.get("OLDPLAYER_ACTIVITY_TITILE");
         _contentBg.width = _width - UIConfig.CONTENT_GAP * 2;
         _contentBg.height = _height - _contentBg.y - UIConfig.CONTENT_GAP;
         this.initUI();
      }
      
      private function __onTabClick(param1:Event) : void
      {
         this.setTab(this._tabBar.selectedIndex);
      }
      
      private function initUI() : void
      {
         this._paneSkin = new MPane_background();
         this._paneSkin.y = _contentBg.y + 25;
         this._paneSkin.x = _contentBg.x + UIConfig.BORDER_GAP;
         this._paneSkin.width = _contentBg.width - UIConfig.BORDER_GAP * 2;
         this._paneSkin.height = _height - this._paneSkin.y - UIConfig.CONTENT_GAP - UIConfig.BORDER_GAP;
         addChild(this._paneSkin);
         this.dpArr = [LangUtil.get("OLDPLAYER_HUIGUIQIANDAO"),LangUtil.get("OLDPLAYER_HUANYINGHUIJIA"),LangUtil.get("OLDPLAYER_HAOYOUDUODUO"),LangUtil.get("OLDPLAYER_CHONGZHITIYAN")];
         this.flagArr = ["qiandao","huijia","haoyou","chongzhi"];
         this.setTabBar();
      }
   }
}

