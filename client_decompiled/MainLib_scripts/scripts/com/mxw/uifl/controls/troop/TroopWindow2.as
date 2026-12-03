package com.mxw.uifl.controls.troop
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.TabButtonBar;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.SwitchController;
   import com.mxw.uifl.controls.marry.MarryTableManager;
   import com.mxw.uifl.events.TroopWindowEvent;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class TroopWindow2 extends UIWindow
   {
      
      private var tabBtnNames:Array;
      
      public var myTroopPane:MyTroopPane;
      
      public var isSelectTab3:Boolean = false;
      
      public var consortPane:ConsortPane;
      
      public var nearCharsPane:NearCharsPane;
      
      public var nearTroopsPane:NearTroopsPane;
      
      private var _contentPane:Sprite;
      
      private var _currentPane:Sprite;
      
      private var _tabBar:TabButtonBar;
      
      private var marryListPane:MarryListPane;
      
      public function TroopWindow2()
      {
         super(515,432,false);
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         this.isSelectTab3 = false;
         if(parent)
         {
            this.parent.removeChild(this);
         }
         if(this.selectPlayerWindowInTroopWindow)
         {
            this.selectPlayerWindowInTroopWindow.remove();
         }
         if(isDestroy)
         {
            API.ui.content.destroyUIWindow(windowName);
         }
      }
      
      public function setTroopData(param1:Object) : void
      {
         this.myTroopPane.setData(param1);
      }
      
      public function refreshCopyState(param1:Boolean) : void
      {
         this.myTroopPane.refreshCopyState(param1);
      }
      
      public function get isAutoAcceptApply() : Boolean
      {
         return this.myTroopPane.checkBox2.selected;
      }
      
      private function showNearTroopsPane() : void
      {
         var _loc1_:TroopWindowEvent = null;
         this.isSelectTab3 = false;
         if(!this.nearTroopsPane)
         {
            this.nearTroopsPane = new NearTroopsPane();
         }
         this._contentPane.addChild(this.nearTroopsPane);
         this.nearTroopsPane.applyBtn.enabled = false;
         this.nearTroopsPane.refreshBtn.enabled = true;
         if(!this.nearTroopsPane.data || this.nearTroopsPane.data.length == 0)
         {
            _loc1_ = new TroopWindowEvent(TroopWindowEvent.REQUEST_NEAR_TROOPS);
            EventManager.dispatchEvent(_loc1_);
         }
      }
      
      public function updateMarryList(param1:Array) : void
      {
         if(this.marryListPane)
         {
            this.marryListPane.setData(param1);
         }
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         _contentBg = new MYellow_background();
         _contentBg.y = 38;
         _contentBg.x = UIConfig.CONTENT_GAP;
         addChild(_contentBg);
         this.tabBtnNames = [LangUtil.get("TROOP_TAB_BTN_MY_TROOP"),LangUtil.get("TROOP_TAB_BTN_NEAR_TROOPS"),LangUtil.get("TROOP_TAB_BTN_NEARCHARS"),LangUtil.get("TROOP_WINDOW_WODE_PEIOU"),LangUtil.get("TROOP_TAB_BTN_MARRY_LIST")];
         this.filtrateTabBtn();
         this._tabBar = new TabButtonBar(MTabButtonF);
         this._tabBar.x = _contentBg.x + 3 + UIConfig.BORDER_GAP;
         this._tabBar.y = _contentBg.y + UIConfig.BORDER_GAP;
         this._tabBar.buttonSize = [UIConfig.btn_width_four];
         this._tabBar.dataProvider = this.tabBtnNames;
         this._tabBar.addEventListener(TabButtonBar.SELECTED_BUTTON,this.selectedBtnHandler);
         this._contentPane = new Sprite();
         this._contentPane.x = _contentBg.x + UIConfig.BORDER_GAP;
         this._contentPane.y = this._tabBar.y + 20;
         addChild(this._contentPane);
         addChild(this._tabBar);
         this._tabBar.selectedIndex = 0;
         title = LangUtil.get("TROOP_TITLE");
      }
      
      public function setNearCharsData(param1:Array) : void
      {
         if(param1.length == 0)
         {
            API.ui.addNotice(CN.TROOP_NEAR_NO_CHARS);
         }
         if(this.nearCharsPane)
         {
            this.nearCharsPane.setData(param1);
         }
      }
      
      override protected function drawWindowLayout() : void
      {
         super.drawWindowLayout();
         if(_contentBg)
         {
            _contentBg.width = _width - UIConfig.CONTENT_GAP * 2;
            _contentBg.height = _height - _contentBg.y - UIConfig.CONTENT_GAP;
         }
      }
      
      private function showNearCharsPane() : void
      {
         var _loc1_:TroopWindowEvent = null;
         this.isSelectTab3 = false;
         if(!this.nearCharsPane)
         {
            this.nearCharsPane = new NearCharsPane();
         }
         this._contentPane.addChild(this.nearCharsPane);
         if(this.nearTroopsPane)
         {
            this.nearTroopsPane.refreshBtn.enabled = true;
         }
         if(!this.nearCharsPane.data || this.nearCharsPane.data.length == 0)
         {
            _loc1_ = new TroopWindowEvent(TroopWindowEvent.REQUEST_NEAR_CHARS);
            EventManager.dispatchEvent(_loc1_);
         }
      }
      
      private function showNearConsortPane() : void
      {
         API.client.Friend_requestTaInfo();
         this.isSelectTab3 = true;
      }
      
      override public function initWindow() : void
      {
         if(Boolean(API.dataCenter.partyStatus) && API.dataCenter.partyStatus.partyCharacters.length > 0)
         {
            API.ui.updataTroopStatus(API.dataCenter.partyStatus);
         }
      }
      
      public function set isShowHPPane(param1:Boolean) : void
      {
         this.myTroopPane.checkBox3.selected = param1;
      }
      
      public function get selectPlayerWindowInTroopWindow() : *
      {
         return API.ui.content.selectPlayerWindowInTroopWindow;
      }
      
      public function updateTroopMemMap(param1:int, param2:int) : void
      {
         this.myTroopPane.updateTroopMemMap(param1,param2);
         if(this.troopHPPane)
         {
            this.troopHPPane.updateTroopMemMap(param1,param2);
         }
      }
      
      public function showKickTip() : void
      {
         MDialog.showMessageDialog(CN.TROOP_KICK_TIP,PopUpMananger.stage);
      }
      
      public function get isAutoAcceptInvite() : Boolean
      {
         return this.myTroopPane.checkBox1.selected;
      }
      
      private function showMyTroopPane() : void
      {
         this.isSelectTab3 = false;
         if(!this.myTroopPane)
         {
            this.myTroopPane = new MyTroopPane();
         }
         this._contentPane.addChild(this.myTroopPane);
      }
      
      private function filtrateTabBtn() : void
      {
         var _loc1_:int = 0;
         if(SwitchController.WEDDING_OFF)
         {
            _loc1_ = this.tabBtnNames.indexOf(LangUtil.get("TROOP_WINDOW_WODE_PEIOU"));
            this.tabBtnNames.splice(_loc1_,1);
         }
         if(!Config.openJuBanHunYan)
         {
            _loc1_ = this.tabBtnNames.indexOf(LangUtil.get("TROOP_TAB_BTN_MARRY_LIST"));
            this.tabBtnNames.splice(_loc1_,1);
         }
      }
      
      public function addSingleTroopData(param1:Object) : void
      {
         this.myTroopPane.addSingleData(param1);
      }
      
      public function updateManifesto(param1:String) : void
      {
         this.myTroopPane.updateManifesto(param1);
      }
      
      private function selectedBtnHandler(param1:Event) : void
      {
         BaseUtil.removeAllChild(this._contentPane);
         switch(this._tabBar.selectedIndex)
         {
            case 0:
               this.showMyTroopPane();
               this._currentPane = this.myTroopPane;
               this.dolayout();
               break;
            case 1:
               this.showNearTroopsPane();
               this._currentPane = this.nearTroopsPane;
               this.dolayout();
               break;
            case 2:
               this.showNearCharsPane();
               this._currentPane = this.nearCharsPane;
               this.dolayout();
               break;
            case 3:
               this.showNearConsortPane();
               break;
            case 4:
               this.showMarryListPane();
               this._currentPane = this.marryListPane;
               this.dolayout();
               this.updateMarryList([]);
               MarryTableManager.getInstance().requestMarryList();
         }
      }
      
      public function changeTroopCaptain(param1:int) : void
      {
         this.myTroopPane.changeTroopCaptain(param1);
         if(param1 != API.dataCenter.stats.id)
         {
            this.myTroopPane.addBtn.enabled = false;
            this.myTroopPane.changeLeaderBtn.enabled = false;
            this.myTroopPane.kickBtn.enabled = false;
         }
      }
      
      public function showRefuseApplyTip(param1:String) : void
      {
         MDialog.showMessageDialog(CN.replaceString(CN.TROOP_REFUSE_APPLY_TIP,param1),PopUpMananger.stage,null,false);
      }
      
      public function updateTroopMemLevel(param1:int, param2:int) : void
      {
         this.myTroopPane.updateTroopMemLevel(param1,param2);
         if(this.troopHPPane)
         {
            this.troopHPPane.updateTroopMemLevel(param1,param2);
         }
      }
      
      override protected function onMouseUpHandler(param1:MouseEvent) : void
      {
         super.onMouseUpHandler(param1);
         if(mouseY >= startDragY)
         {
            return;
         }
         PopUpMananger.stage.removeEventListener(MouseEvent.MOUSE_UP,this.onMouseUpHandler);
         this.stopDrag();
         UIConfig.isTroopSearchPane = false;
         if(this.selectPlayerWindowInTroopWindow)
         {
            this.removeChild(this.selectPlayerWindowInTroopWindow);
            this.selectPlayerWindowInTroopWindow.x += this.x;
            this.selectPlayerWindowInTroopWindow.y += this.y;
            API.ui.content.setDOShow2(this.selectPlayerWindowInTroopWindow,true);
         }
      }
      
      override protected function onMouseDownHandler(param1:MouseEvent) : void
      {
         super.onMouseDownHandler(param1);
         if(mouseY >= startDragY)
         {
            return;
         }
         if(param1.target is MButton3)
         {
            return;
         }
         super.onMouseDownHandler(param1);
         UIConfig.isTroopSearchPane = true;
         if(this.selectPlayerWindowInTroopWindow)
         {
            API.ui.content.setDOShow2(this.selectPlayerWindowInTroopWindow,false);
            this.selectPlayerWindowInTroopWindow.x -= this.x;
            this.selectPlayerWindowInTroopWindow.y -= this.y;
            addChild(this.selectPlayerWindowInTroopWindow);
         }
      }
      
      private function showMarryListPane() : void
      {
         this.isSelectTab3 = false;
         if(!this.marryListPane)
         {
            this.marryListPane = new MarryListPane();
         }
         this._contentPane.addChild(this.marryListPane);
      }
      
      public function get troopHPPane() : *
      {
         return API.ui.content.troopHPPane;
      }
      
      public function showConsortPane() : void
      {
         if(this.consortPane == null)
         {
            this.consortPane = new ConsortPane();
         }
         else
         {
            this.consortPane.updateUi();
         }
         this._contentPane.addChild(this.consortPane);
         this._currentPane = this.consortPane;
         this.dolayout();
      }
      
      public function setNearTroopsData(param1:Array) : void
      {
         if(param1.length == 0)
         {
            API.ui.addNotice(CN.TROOP_NEAR_NO_TROOP);
         }
         if(this.nearTroopsPane)
         {
            this.nearTroopsPane.setData(param1);
         }
      }
      
      public function removeTroopData() : void
      {
         this.myTroopPane.removeData();
      }
      
      private function dolayout() : void
      {
         if(this._currentPane)
         {
            setSize(this._currentPane.width + 26,this._currentPane.height + this._contentPane.y + 13);
         }
      }
   }
}

