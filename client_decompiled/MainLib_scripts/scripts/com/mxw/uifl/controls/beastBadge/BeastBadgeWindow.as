package com.mxw.uifl.controls.beastBadge
{
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.TabButtonBar;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.familly.ProgressView;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class BeastBadgeWindow extends UIWindow
   {
      
      private var _tabBtnNames:Array;
      
      private var _contentPane:Sprite;
      
      private var _badgeComposePane:BadgeComposePane;
      
      private var _stoneComposePane:StoneComposePane;
      
      private var _tabBar:TabButtonBar;
      
      private var _OKBtn:MButtonF;
      
      private var _itemData:Object;
      
      public function BeastBadgeWindow()
      {
         super(340,400,false);
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         super.onCloseBtnClick(param1);
         this.removeEventListeners();
         ProgressView.hideProgress(this);
         UIConfig.isDropItem = false;
         UIConfig.dropValidateFun = null;
         UIConfig.isEnableDrag = true;
         if(this.stoneComposePane)
         {
            this.stoneComposePane.dispose();
         }
         else
         {
            this.badgeComposePane.dispose();
         }
      }
      
      private function addEventListeners() : void
      {
         this._tabBar.addEventListener(TabButtonBar.SELECTED_BUTTON,this.selectedBtnHandler,false,0,true);
         this._OKBtn.addEventListener(MouseEvent.CLICK,this.OKBtnClickHandler,false,0,true);
      }
      
      private function selectedBtnHandler(param1:Event) : void
      {
         BaseUtil.removeAllChild(this._contentPane);
         switch(this._tabBar.selectedIndex)
         {
            case 0:
               this.showStoneComposePane();
               this._OKBtn.text = LangUtil.get("CREATESTONE_START_BTN");
               break;
            case 1:
               this.showBadgeComposePane();
               this._OKBtn.text = LangUtil.get("HUIZAHNG_START");
         }
      }
      
      private function showStoneComposePane() : void
      {
         if(!this._stoneComposePane)
         {
            this._stoneComposePane = new StoneComposePane(_contentBg.width,_contentBg.height);
         }
         else
         {
            this._badgeComposePane.backItemToEquip();
         }
         this._contentPane.addChild(this._stoneComposePane);
      }
      
      private function showBadgeComposePane() : void
      {
         if(!this._badgeComposePane)
         {
            this._badgeComposePane = new BadgeComposePane(_contentBg.width,_contentBg.height);
         }
         else
         {
            this._badgeComposePane.backItemToEquip();
         }
         this._contentPane.addChild(this._badgeComposePane);
      }
      
      public function init(param1:int = 0, param2:ItemData = null) : void
      {
         this._tabBar.selectedIndex = param1;
         if(param2)
         {
            this._itemData = param2;
            if(param1 == 0)
            {
               this.stoneComposePane.dropItemHandler(param2,null);
            }
            else
            {
               this.badgeComposePane.dropItemHandler(param2,null);
            }
         }
      }
      
      private function OKBtnClickHandler(param1:MouseEvent) : void
      {
         switch(this._tabBar.selectedIndex)
         {
            case 0:
               this._stoneComposePane.submitToHandle();
               break;
            case 1:
               this._badgeComposePane.upgradeEquip();
         }
      }
      
      private function removeEventListeners() : void
      {
         this._tabBar.removeEventListener(TabButtonBar.SELECTED_BUTTON,this.selectedBtnHandler);
         this._OKBtn.removeEventListener(MouseEvent.CLICK,this.OKBtnClickHandler);
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         title = LangUtil.get("BEASTBADGE_WINDOW_TITTLE");
         this._tabBtnNames = [LangUtil.get("CREATESTONE"),LangUtil.get("BEASTBADGE_CREATE")];
         this._tabBar = new TabButtonBar(MTabButtonF);
         this._tabBar.x = 3 + UIConfig.BORDER_GAP;
         this._tabBar.y = 40;
         this._tabBar.buttonSize = [UIConfig.btn_width_five];
         this._tabBar.dataProvider = this._tabBtnNames;
         addChild(this._tabBar);
         _contentBg = new MYellow_background();
         _contentBg.y = 60;
         _contentBg.x = UIConfig.BORDER_GAP;
         _contentBg.width = _width - 10;
         _contentBg.height = _height - 90;
         addChild(_contentBg);
         this._contentPane = new Sprite();
         this._contentPane.x = _contentBg.x;
         this._contentPane.y = _contentBg.y;
         addChild(this._contentPane);
         this._OKBtn = new MButtonF();
         this._OKBtn.width = UIConfig.btn_width_four;
         this._OKBtn.text = LangUtil.get("CREATESTONE_START_BTN");
         this._OKBtn.x = _width - this._OKBtn.width >> 1;
         this._OKBtn.y = _height - this._OKBtn.height - UIConfig.BORDER_GAP;
         addChild(this._OKBtn);
         this.addEventListeners();
      }
      
      public function get stoneComposePane() : StoneComposePane
      {
         return this._stoneComposePane;
      }
      
      public function get badgeComposePane() : BadgeComposePane
      {
         return this._badgeComposePane;
      }
   }
}

