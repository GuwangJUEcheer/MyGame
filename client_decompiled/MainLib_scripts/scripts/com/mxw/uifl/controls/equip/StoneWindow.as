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
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class StoneWindow extends UIWindow
   {
      
      private var _currentWindow:IEquipWindow;
      
      private var _tabBar:TabButtonBar;
      
      private var _contentBox:MUIComponent;
      
      private var _item:ItemData;
      
      private var _cursor:UpShelfCursor;
      
      private var _stoneExtirpateWindow:StoneExtirpateWindow;
      
      private var _stoneCompositeWIndow:StoneCompositeWindow;
      
      private var _stoneLuckyCompositeWindow:StoneLuckyCompositeWindow;
      
      private var _upgradeBtn:MButton3;
      
      public function StoneWindow()
      {
         super(332,399);
         dats = [ImgType.BaoShi];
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
         if(Boolean(this._currentWindow) && Boolean(DisplayObject(this._currentWindow).parent))
         {
            this._contentBox.removeChild(DisplayObject(this._currentWindow));
         }
         if(this._currentWindow)
         {
            this._currentWindow.backItemToEquip();
         }
         switch(this._tabBar.selectedIndex)
         {
            case 0:
               this._upgradeBtn.visible = true;
               if(!this._stoneCompositeWIndow)
               {
                  this._stoneCompositeWIndow = new StoneCompositeWindow();
               }
               this._currentWindow = this._stoneCompositeWIndow;
               this._currentWindow.showView();
               if(this._item)
               {
                  this._stoneCompositeWIndow.validateItem(this._item);
               }
               this._item = null;
               break;
            case 1:
               this._upgradeBtn.visible = false;
               if(!this._stoneExtirpateWindow)
               {
                  this._stoneExtirpateWindow = new StoneExtirpateWindow();
               }
               this._currentWindow = this._stoneExtirpateWindow;
               this._currentWindow.showView();
               break;
            case 2:
               this._upgradeBtn.visible = true;
               if(!this._stoneLuckyCompositeWindow)
               {
                  this._stoneLuckyCompositeWindow = new StoneLuckyCompositeWindow();
               }
               this._currentWindow = this._stoneLuckyCompositeWindow;
               this._currentWindow.showView();
         }
         if(this._currentWindow)
         {
            this._contentBox.addChild(this._currentWindow as DisplayObject);
         }
      }
      
      override protected function onDatReady() : void
      {
         this.selectedBtnHandler(null);
      }
      
      private function upgradeHandler(param1:Event) : void
      {
         if(this._currentWindow)
         {
            this._currentWindow.submitToHandle();
         }
      }
      
      public function init(param1:int = 0) : void
      {
         this._tabBar.selectedIndex = param1;
      }
      
      override protected function onremoveFromStage(param1:Event) : void
      {
         this.backItemToEquip();
         super.onremoveFromStage(param1);
      }
      
      public function get stoneCompositeWIndow() : StoneCompositeWindow
      {
         return this._stoneCompositeWIndow;
      }
      
      public function showCompositeWindow(param1:ItemData) : void
      {
         if(this._tabBar.selectedIndex != 0)
         {
            this._item = param1;
            this._tabBar.selectedIndex = 0;
         }
         else
         {
            this._stoneCompositeWIndow.validateItem(param1);
         }
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         title = CN.EQUIP_STONE_WINDOW_TITLE;
         this._tabBar = new TabButtonBar(MTabButtonF);
         this._tabBar.x = 10;
         this._tabBar.y = 38;
         this._tabBar.dataProvider = CN.EQUIP_STONE_TAB_NAMES;
         this._contentBox = new MUIComponent();
         this._contentBox.setSize(_width - UIConfig.BORDER_GAP * 2,_height - 91);
         this._contentBox.setPosition(UIConfig.BORDER_GAP,this._tabBar.y + 20);
         addChild(this._contentBox);
         addChild(this._tabBar);
         this._contentBox.setSkin(MYellow_background);
         this._tabBar.addEventListener(TabButtonBar.SELECTED_BUTTON,this.selectedBtnHandler,false,0,true);
         this._upgradeBtn = new MButtonF();
         this._upgradeBtn.isScale9Grid = true;
         this._upgradeBtn.text = CN.EQUIP_STRENGTH_STRENGTH_BTN_NAMES[4];
         this._upgradeBtn.x = _width - this._upgradeBtn.width - UIConfig.BORDER_GAP;
         this._upgradeBtn.y = _height - this._upgradeBtn.height - UIConfig.BORDER_GAP;
         addChild(this._upgradeBtn);
         this._upgradeBtn.addEventListener(MouseEvent.CLICK,this.upgradeHandler,false,0,true);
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

