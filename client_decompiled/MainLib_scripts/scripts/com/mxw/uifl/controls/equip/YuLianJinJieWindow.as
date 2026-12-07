package com.mxw.uifl.controls.equip
{
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.api.IEquipWindow;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.TabButtonBar;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class YuLianJinJieWindow extends UIWindow
   {
      
      private var _currentWindow:IEquipWindow;
      
      private var _tabBar:TabButtonBar;
      
      private var _gouYuResetPanel:GouYuResetPanel;
      
      private var _gouYuCompositePanel:GouYuCompositePanel;
      
      private var _yuLianUpgragePanel:YuLianUpgragePanel;
      
      private var _item:ItemData;
      
      private var _cursor:UpShelfCursor;
      
      private var _upgradeBtn:MButton3;
      
      public function YuLianJinJieWindow()
      {
         super(360,407,false);
         dats = [ImgType.BaoShi,ImgType.FuZhuWuPin];
      }
      
      public function operationResultHandler(... rest) : void
      {
         if(this._currentWindow)
         {
            this._currentWindow.operationResultHandler(rest);
         }
      }
      
      private function selectedBtnHandler(param1:Event) : void
      {
         if(!isDatReady())
         {
            return;
         }
         if(this._currentWindow)
         {
            this._currentWindow.backItemToEquip();
         }
         if(Boolean(this._currentWindow) && Boolean(DisplayObject(this._currentWindow).parent))
         {
            MUIComponent(_contentBg).removeChild(DisplayObject(this._currentWindow));
         }
         switch(this._tabBar.selectedIndex)
         {
            case 0:
               this._upgradeBtn.text = CN.EQUIP_STRENGTH_STRENGTH_BTN_NAMES[3];
               this._upgradeBtn.isDelay = false;
               if(!this._yuLianUpgragePanel)
               {
                  this._yuLianUpgragePanel = new YuLianUpgragePanel();
               }
               this._currentWindow = this._yuLianUpgragePanel;
               break;
            case 1:
               this._upgradeBtn.text = CN.EQUIP_STRENGTH_STRENGTH_BTN_NAMES[4];
               this._upgradeBtn.isDelay = false;
               if(!this._gouYuCompositePanel)
               {
                  this._gouYuCompositePanel = new GouYuCompositePanel();
               }
               this._currentWindow = this._gouYuCompositePanel;
               break;
            case 2:
               this._upgradeBtn.text = CN.EQUIP_STRENGTH_STRENGTH_BTN_NAMES[1];
               this._upgradeBtn.isDelay = true;
               if(!this._gouYuResetPanel)
               {
                  this._gouYuResetPanel = new GouYuResetPanel();
               }
               this._currentWindow = this._gouYuResetPanel;
         }
         if(this._currentWindow)
         {
            this._currentWindow.showView();
            if(this._item)
            {
               this._currentWindow.validateItem(this._item);
            }
            this._item = null;
            MUIComponent(_contentBg).addChild(this._currentWindow as DisplayObject);
         }
      }
      
      override protected function onDatReady() : void
      {
         this.selectedBtnHandler(null);
      }
      
      public function showWindow(param1:int, param2:Object) : void
      {
         this._item = param2 as ItemData;
         if(this._tabBar.selectedIndex != param1)
         {
            this._tabBar.selectedIndex = param1;
         }
         else
         {
            this.selectedBtnHandler(null);
         }
         EventManager.addEventListener(EventManager.ITEM_DATAS_CHANGED,this.itemDataChangedHandler);
      }
      
      private function upgradeHandler(param1:Event) : void
      {
         if(this._currentWindow)
         {
            this._currentWindow.submitToHandle();
         }
      }
      
      override protected function onremoveFromStage(param1:Event) : void
      {
         this.backItemToEquip();
         EventManager.removeEventListener(EventManager.ITEM_DATAS_CHANGED,this.itemDataChangedHandler);
         super.onremoveFromStage(param1);
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         title = CN.YU_LIAN_JIN_JIE_WINDOW_TITLE;
         this._tabBar = new TabButtonBar(MTabButtonF);
         this._tabBar.x = 10;
         this._tabBar.y = 38;
         this._tabBar.dataProvider = CN.YU_LIAN_TAB_BUTTON_NAMES;
         _contentBg = new MUIComponent();
         MUIComponent(_contentBg).setSize(_width - UIConfig.BORDER_GAP * 2,_height - 91);
         MUIComponent(_contentBg).setPosition(UIConfig.BORDER_GAP,this._tabBar.y + 20);
         addChild(_contentBg);
         addChild(this._tabBar);
         MUIComponent(_contentBg).setSkin(MYellow_background);
         this._tabBar.addEventListener(TabButtonBar.SELECTED_BUTTON,this.selectedBtnHandler,false,0,true);
         this._upgradeBtn = new MButtonF();
         this._upgradeBtn.isScale9Grid = true;
         this._upgradeBtn.text = CN.EQUIP_STRENGTH_STRENGTH_BTN_NAMES[3];
         this._upgradeBtn.x = _width - this._upgradeBtn.width - UIConfig.BORDER_GAP - 5;
         this._upgradeBtn.y = _height - this._upgradeBtn.height - UIConfig.BORDER_GAP;
         addChild(this._upgradeBtn);
         this._upgradeBtn.addEventListener(MouseEvent.CLICK,this.upgradeHandler,false,0,true);
      }
      
      private function itemDataChangedHandler(param1:Event) : void
      {
         this._currentWindow.updateView();
      }
      
      private function backItemToEquip() : void
      {
         if(this._currentWindow)
         {
            this._currentWindow.backItemToEquip();
         }
      }
   }
}

