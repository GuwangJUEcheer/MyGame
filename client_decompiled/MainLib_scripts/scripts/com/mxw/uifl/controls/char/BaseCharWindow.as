package com.mxw.uifl.controls.char
{
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.TabButtonBar;
   import com.mxw.uifl.base.controls.UIWindow;
   import flash.display.Sprite;
   import flash.events.Event;
   
   public class BaseCharWindow extends UIWindow
   {
      
      protected var _content:Sprite;
      
      protected var _currentPanel:Sprite;
      
      protected var _panelIndex:int = -1;
      
      protected var _buttonContainer:TabButtonBar;
      
      protected var _tabIndex:int = -1;
      
      protected var _tabBar:TabButtonBar;
      
      public function BaseCharWindow()
      {
         super(517,440,false);
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         _contentBg = new MYellow_background();
         _contentBg.y = 38;
         _contentBg.x = UIConfig.CONTENT_GAP;
         _contentBg.width = _width - UIConfig.CONTENT_GAP * 2;
         _contentBg.height = _height - UIConfig.CONTENT_GAP - 38;
         addChild(_contentBg);
         this._tabBar = new TabButtonBar(MTabButtonF);
         this._tabBar.x = _contentBg.x + 2;
         this._tabBar.y = _contentBg.y + 2;
         this._tabBar.dataProvider = this.getTopTabNames();
         this._tabBar.addEventListener(TabButtonBar.SELECTED_BUTTON,this.selectedTabButtonHandler);
         this._buttonContainer = new TabButtonBar(MButtonF,false);
         this._buttonContainer.buttonSize = [UIConfig.btn_width_four];
         this._buttonContainer.verticalGap = 4;
         this._buttonContainer.x = this._tabBar.x + 4;
         this._buttonContainer.y = this._tabBar.y + 22;
         addChild(this._buttonContainer);
         this._buttonContainer.addEventListener(TabButtonBar.SELECTED_BUTTON,this.updatePanelHandler);
         this._content = new Sprite();
         this._content.x = this._buttonContainer.x + 65;
         this._content.y = this._tabBar.y + 20;
         addChild(this._content);
         addChild(this._tabBar);
         this._tabBar.selectedIndex = 0;
         this.updateButtons(this._tabBar.selectedIndex);
      }
      
      protected function createButtons() : void
      {
         this._panelIndex = -1;
         this.updatePanel(0);
      }
      
      private function updatePanel(param1:int) : void
      {
         if(this._panelIndex != param1)
         {
            this._panelIndex = param1;
            this._buttonContainer.selectedIndex = param1;
            this.createPanel();
         }
      }
      
      protected function createGongFaPanel() : void
      {
      }
      
      protected function updatePanelHandler(param1:Event) : void
      {
         this.updatePanel(this._buttonContainer.selectedIndex);
      }
      
      public function setPanel(param1:int, param2:int) : void
      {
         this.updateButtons(param1);
         this.updatePanel(param2);
      }
      
      protected function createCharPanel() : void
      {
      }
      
      protected function createBingQiPanel() : void
      {
      }
      
      protected function createHuoYingShouJiPanel() : void
      {
      }
      
      protected function getTopTabNames() : Array
      {
         return LangUtil.get("CHARWINDOE_TAB_NAMES").split("#");
      }
      
      protected function createPanel() : void
      {
         if(Boolean(this._currentPanel) && Boolean(this._currentPanel.parent))
         {
            this._content.removeChild(this._currentPanel);
         }
         this._currentPanel = null;
         switch(this._tabIndex)
         {
            case 0:
               this.createCharPanel();
               break;
            case 1:
               this.createGongFaPanel();
               break;
            case 2:
               this.createBingQiPanel();
               break;
            case 3:
               this.createHuoYingShouJiPanel();
         }
         if(this._currentPanel)
         {
            this._content.addChild(this._currentPanel);
         }
      }
      
      protected function selectedTabButtonHandler(param1:Event) : void
      {
         this.updateButtons(this._tabBar.selectedIndex);
      }
      
      private function updateButtons(param1:int) : void
      {
         if(this._tabIndex != param1)
         {
            this._tabIndex = param1;
            this._tabBar.selectedIndex = param1;
            this.createButtons();
         }
      }
   }
}

