package com.mxw.uifl.controls.kuafu
{
   import com.mxw.common.API;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.managers.CallaterManager;
   import com.mxw.uifl.base.managers.DragManager;
   import com.mxw.uifl.base.managers.MenuManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.controls.DestroyWindow;
   import com.mxw.uifl.controls.GirdCool;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   
   public class KuaFuCell extends SimpleItemCell
   {
      
      public static const CELL_MENU_NAMES:Array = [LangUtil.get("MENU_SHIYONG"),LangUtil.get("MENU_XIAOHUI")];
      
      private var _timeId:int;
      
      private var _destroyWindow:DestroyWindow;
      
      protected var coolDownSprite:GirdCool;
      
      public function KuaFuCell(param1:Boolean = true)
      {
         super(param1);
         doubleClickEnabled = true;
         mouseChildren = false;
         addEventListener(MouseEvent.CLICK,this.clickItemHandler);
         addEventListener(MouseEvent.MOUSE_DOWN,this.dragItemHandler);
         addEventListener(MouseEvent.MOUSE_OUT,this.mouseOutHandler);
         addEventListener(MouseEvent.DOUBLE_CLICK,this.doubleClickHandler);
      }
      
      private function mouseOutHandler(param1:MouseEvent) : void
      {
         removeEventListener(MouseEvent.MOUSE_MOVE,this.mouseMoveHandler);
      }
      
      override public function hideIcon() : void
      {
         super.hideIcon();
         this.removeCoolDown();
         useHandCursor = buttonMode = false;
      }
      
      private function dragItemHandler(param1:MouseEvent) : void
      {
         if(_itemData)
         {
            addEventListener(MouseEvent.MOUSE_MOVE,this.mouseMoveHandler);
         }
      }
      
      override protected function dropItemHandler(param1:MouseEvent) : void
      {
         removeEventListener(MouseEvent.MOUSE_MOVE,this.mouseMoveHandler);
         var _loc2_:DragManager = DragManager.getInstance();
         if(Boolean(_loc2_.dragData) && _dropItemFun != null)
         {
            if(_loc2_.dragSource == DragManager.ITEM_WINDOW)
            {
               _dropItemFun(_loc2_.dragData,this,true);
            }
            else if(_loc2_.dragSource == DragManager.KUAFU_WINDOW)
            {
               _dropItemFun(_loc2_.dragData,this,false);
            }
            CallaterManager.callater(removeProxy);
         }
      }
      
      public function onClickMenuCell(param1:String) : void
      {
         switch(param1)
         {
            case CELL_MENU_NAMES[0]:
               if(!KuaFuManager.getInstance().isInKuaFuBattle)
               {
                  return;
               }
               if(!API.skillHandler.isItemCooling(_itemData.id))
               {
                  API.client.requestWarBag_useItem(_itemData.position,_itemData.id);
               }
               break;
            case CELL_MENU_NAMES[1]:
               if(!this._destroyWindow)
               {
                  this._destroyWindow = new DestroyWindow();
                  this._destroyWindow.type = 1;
               }
               this._destroyWindow.setData(_itemData);
               PopUpMananger.centerWindow(this._destroyWindow,true);
         }
      }
      
      override protected function clickItemHandler(param1:MouseEvent) : void
      {
         if(_itemData)
         {
            this._timeId = setTimeout(this.clickItemNow,250);
         }
      }
      
      private function doubleClickHandler(param1:MouseEvent) : void
      {
         clearTimeout(this._timeId);
         if(Boolean(_itemData) && KuaFuManager.getInstance().isInKuaFuBattle)
         {
            API.client.requestWarBag_useItem(_itemData.position,_itemData.id);
            MenuManager.getInstance().hideMenu();
         }
      }
      
      private function mouseMoveHandler(param1:MouseEvent) : void
      {
         DragManager.getInstance().createDragDataProxy(stage,MovieClip(_icon),_itemData,DragManager.KUAFU_WINDOW);
         MenuManager.getInstance().hideMenu();
         removeEventListener(MouseEvent.MOUSE_MOVE,this.mouseMoveHandler);
      }
      
      override protected function showIcon() : void
      {
         super.showIcon();
         useHandCursor = buttonMode = true;
         countLabel.text = _itemData.count + "";
      }
      
      public function showCoolDown(param1:int, param2:int) : void
      {
         if(!this.coolDownSprite)
         {
            this.coolDownSprite = new GirdCool();
            this.addChild(this.coolDownSprite);
         }
         if(param1 <= 0)
         {
            this.removeCoolDown();
            return;
         }
         this.coolDownSprite.setCoolDown(param2 - param1,param2);
      }
      
      private function clickItemNow() : void
      {
         clearTimeout(this._timeId);
         if(UIConfig.isDropItem)
         {
            UIConfig.dropValidateFun(_itemData,false);
            return;
         }
         var _loc1_:Point = new Point();
         _loc1_ = this.localToGlobal(_loc1_);
         _loc1_.x += 20;
         _loc1_.y += 20;
         if(KuaFuManager.getInstance().isInKuaFuBattle)
         {
            MenuManager.getInstance().showMenu(CELL_MENU_NAMES,_loc1_,null,this.onClickMenuCell);
         }
         else
         {
            MenuManager.getInstance().showMenu([CELL_MENU_NAMES[1]],_loc1_,null,this.onClickMenuCell);
         }
      }
      
      protected function removeCoolDown() : void
      {
         if(this.coolDownSprite)
         {
            this.coolDownSprite.destroy();
            this.coolDownSprite = null;
         }
      }
   }
}

