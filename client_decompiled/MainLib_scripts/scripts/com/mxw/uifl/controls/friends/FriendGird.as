package com.mxw.uifl.controls.friends
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.uifl.base.controls.MPopupMenu;
   import com.mxw.uifl.base.events.MPopupMenuEvent;
   import com.mxw.uifl.base.managers.CallaterManager;
   import com.mxw.uifl.experience.InputWithBg;
   import com.mxw.uifl.uiManage.FriendChatManage;
   import fl.controls.List;
   import fl.data.DataProvider;
   import fl.events.ListEvent;
   import flash.display.Sprite;
   import flash.geom.Point;
   
   public class FriendGird extends Sprite
   {
      
      private var _title:InputWithBg;
      
      private var _bg:Sprite;
      
      private var _height:Number = 265;
      
      private var _width:Number = 269;
      
      private var _popupMenu:MPopupMenu;
      
      private var _type:int = 0;
      
      private var _isDouble:Boolean = false;
      
      private var _list:List;
      
      public function FriendGird(param1:int = 0)
      {
         var _loc2_:Sprite = null;
         var _loc4_:Sprite = null;
         var _loc5_:Sprite = null;
         super();
         this._type = param1;
         if(this._type == ShituList.TYPE_PRENTICE || this._type == ShituList.TYPE_TEACHER)
         {
            this._width = 269;
            this._height = 240;
         }
         this._bg = new MYellow_background();
         this._bg.width = this._width;
         this._bg.height = this._height;
         this.addChild(this._bg);
         _loc2_ = new LineHPicF();
         _loc2_.width = this._bg.width;
         _loc2_.y = 22 - _loc2_.height;
         var _loc3_:Sprite = new TableSeparatorLineF();
         _loc4_ = new TableSeparatorLineF();
         _loc5_ = new TableSeparatorLineF();
         _loc3_.x = 116;
         _loc4_.x = 192;
         _loc5_.x = 245;
         this._bg.addChild(_loc2_);
         this._bg.addChild(_loc3_);
         this._bg.addChild(_loc4_);
         this._bg.addChild(_loc5_);
         this._title = new InputWithBg(this._width,22);
         this._title.y = 1;
         this._title.hideBg();
         this.addChild(this._title);
         this._list = new List();
         this.addChild(this._list);
         if(this._type == FriendWindow2.TYPE_CHOU_REN)
         {
            this._title.setText(CN.FRIEND_GIFD_TITLE_1);
            this._list.setStyle("cellRenderer",EnemyItemRenderer);
         }
         else if(this._type == ShituList.TYPE_PRENTICE || this._type == ShituList.TYPE_TEACHER)
         {
            this._title.setText(LangUtil.get("FRIEND_GIFD_TITLE_3"));
            this._list.setStyle("cellRenderer",ShituItemRenderer);
         }
         else if(this._type == FriendWindow2.TYPE_LIKEMAN)
         {
            this._title.setText(LangUtil.get("FRIEND_GIFD_TITLE_4"));
            this._list.setStyle("cellRenderer",FriendItemRenderer);
         }
         else
         {
            this._title.setText(CN.FRIEND_GIFD_TITLE_2);
            this._list.setStyle("cellRenderer",OtherItemRenderer);
         }
         this._list.width = this._width - 4;
         this._list.height = this._height - 30;
         this._list.x = this._title.x;
         this._list.y = this._title.y + this._title.height + 1;
         this._list.rowHeight = 23;
         this._list.addEventListener(ListEvent.ITEM_CLICK,this.onListHand);
         this._list.doubleClickEnabled = true;
         this._list.addEventListener(ListEvent.ITEM_DOUBLE_CLICK,this.onDoubleHand);
         this._popupMenu = new MPopupMenu([]);
         this._popupMenu.addEventListener(MPopupMenuEvent.UI_MENU_ITEM_CLICK,this.onMenuHand);
         var _loc6_:DataProvider = new DataProvider();
         this._list.dataProvider = _loc6_;
      }
      
      public function setData(param1:Array) : void
      {
         var _loc2_:DataProvider = new DataProvider(param1);
         this._list.dataProvider = _loc2_;
      }
      
      private function onMenuHand(param1:MPopupMenuEvent) : void
      {
         param1.stopImmediatePropagation();
         var _loc2_:MPopupMenuEvent = new MPopupMenuEvent(MPopupMenuEvent.UI_MENU_ITEM_CLICK,true);
         _loc2_.itemText = param1.itemText;
         _loc2_.object = param1.object;
         this.dispatchEvent(_loc2_);
      }
      
      private function onTimerHand() : void
      {
         var _loc1_:Array = null;
         var _loc2_:Array = null;
         if(!this._isDouble)
         {
            switch(this._type)
            {
               case FriendWindow2.TYPE_LIKEMAN:
                  if(this._popupMenu.getData().isOnline)
                  {
                     _loc1_ = [CN.FRIEND_QUERY,CN.FRIEND_CHAT,CN.FRIEND_PRIVATE,CN.FRIEND_TEAM,CN.FRIEND_SHOP,CN.FRIEND_DEL,CN.FRIEND_BLACK];
                     if(Config.openZengHua)
                     {
                        _loc1_.splice(_loc1_.length - 2,0,CN.ZENGHUA);
                     }
                     this._popupMenu.resetItem(_loc1_);
                  }
                  else
                  {
                     this._popupMenu.resetItem([CN.FRIEND_DEL,CN.FRIEND_BLACK]);
                  }
                  break;
               case FriendWindow2.TYPE_LASTLINK:
                  if(this._popupMenu.getData().isOnline)
                  {
                     _loc2_ = [CN.FRIEND_QUERY,CN.FRIEND_CHAT,CN.FRIEND_PRIVATE,CN.FRIEND_TEAM,CN.FRIEND_SHOP,CN.FRIEND_DEL,CN.FRIEND_BLACK];
                     if(!FriendChatManage.getInstance().buddyData.isFriend(this._popupMenu.getData().id))
                     {
                        _loc2_.splice(1,0,CN.TROOP_MENU_ADD_FRIEND);
                     }
                     this._popupMenu.resetItem(_loc2_);
                  }
                  else
                  {
                     this._popupMenu.resetItem([CN.FRIEND_DEL,CN.FRIEND_BLACK]);
                  }
                  break;
               case FriendWindow2.TYPE_CHOU_REN:
                  if(this._popupMenu.getData().isOnline)
                  {
                     this._popupMenu.resetItem([CN.FRIEND_QUERY,CN.FRIEND_DA_TAN,CN.FRIEND_DEL]);
                  }
                  else
                  {
                     this._popupMenu.resetItem([CN.FRIEND_DEL]);
                  }
                  break;
               case FriendWindow2.TYPE_BLACKLIST:
                  if(this._popupMenu.getData().isOnline)
                  {
                     this._popupMenu.resetItem([CN.FRIEND_QUERY,CN.FRIEND_MOVE]);
                  }
                  else
                  {
                     this._popupMenu.resetItem([CN.FRIEND_MOVE]);
                  }
                  break;
               case ShituList.TYPE_PRENTICE:
                  if(this._popupMenu.getData().isOnline)
                  {
                     this._popupMenu.resetItem([CN.FRIEND_QUERY,CN.FRIEND_CHAT,CN.FRIEND_PRIVATE,CN.FRIEND_TEAM,CN.FRIEND_SHOP]);
                     break;
                  }
                  return;
               case ShituList.TYPE_TEACHER:
                  if(this._popupMenu.getData().isOnline)
                  {
                     this._popupMenu.resetItem([CN.FRIEND_QUERY,CN.FRIEND_CHAT,CN.FRIEND_PRIVATE,CN.FRIEND_TEAM,CN.FRIEND_SHOP,LangUtil.get("ZHUCHU_SHIMEN")]);
                  }
                  else
                  {
                     this._popupMenu.resetItem([LangUtil.get("ZHUCHU_SHIMEN")]);
                  }
            }
            API.ui.content.setDOShow2(this._popupMenu,true);
         }
         this._isDouble = false;
      }
      
      private function onListHand(param1:ListEvent) : void
      {
         var _loc2_:Point = null;
         _loc2_ = this.localToGlobal(new Point(this.mouseX,this.mouseY));
         this._popupMenu.x = _loc2_.x;
         this._popupMenu.y = _loc2_.y;
         this._popupMenu.setData(param1.item);
         CallaterManager.callater(this.onTimerHand);
      }
      
      private function onDoubleHand(param1:ListEvent) : void
      {
         if(this._popupMenu.parent)
         {
            this._popupMenu.parent.removeChild(this._popupMenu);
         }
         this._isDouble = true;
         if(param1.item.isOnline)
         {
            FriendChatManage.getInstance().openChat(param1.item.id,param1.item.name);
         }
         else
         {
            API.ui.addNotice(CN.ON_LINE_PLAYER);
         }
      }
   }
}

