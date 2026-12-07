package com.mxw.uifl.controls.friends
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MPromptWindow;
   import com.mxw.uifl.base.controls.TabButtonBar;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.events.MPopupMenuEvent;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.buddy.BuddyMemeber;
   import com.mxw.uifl.controls.marry.MarryTableManager;
   import com.mxw.uifl.events.ChatEvent;
   import com.mxw.uifl.events.FriendPaneEvent;
   import com.mxw.uifl.events.TroopWindowEvent;
   import com.mxw.uifl.uiManage.FriendChatManage;
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextFieldType;
   
   public class FriendWindow2 extends UIWindow
   {
      
      public static const TYPE_LIKEMAN:int = 0;
      
      public static const TYPE_LASTLINK:int = 2;
      
      public static const TYPE_BLACKLIST:int = 3;
      
      public static const TYPE_CHOU_REN:int = 4;
      
      public static const TYPE_TEACHER_PRENTICE:int = 5;
      
      private var tabBtnIndexs:Array = [TYPE_LIKEMAN,TYPE_TEACHER_PRENTICE,TYPE_CHOU_REN,TYPE_BLACKLIST,TYPE_LASTLINK];
      
      private var _tabLast:FriendTabLast;
      
      private var _tabChouRen:ChouRenTab;
      
      private var _tabList:FriendTabList;
      
      private var _tabBar:TabButtonBar;
      
      private var _tabBtnNameS:Array = [];
      
      private var _daTanView:MPromptWindow;
      
      private var _tabLink:FriendTabLink;
      
      private var _curType:uint = 0;
      
      private var _tabShitu:ShituList;
      
      public function FriendWindow2()
      {
         super(295,370,false);
      }
      
      private function hideTab(param1:DisplayObject) : void
      {
         if(Boolean(param1) && Boolean(param1.parent))
         {
            param1.parent.removeChild(param1);
         }
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         if(API.ui.content.selectPlayerWindow)
         {
            API.ui.content.selectPlayerWindow.remove();
         }
         removeEventListener(MPopupMenuEvent.UI_MENU_ITEM_CLICK,this.onMenuHand);
         super.onCloseBtnClick(param1);
      }
      
      private function __conDelFriend(param1:String, param2:BuddyMemeber) : void
      {
         var _loc3_:FriendPaneEvent = null;
         if(param1 == null)
         {
            return;
         }
         if(param1 == "")
         {
            MDialog.showMessageDialog(CN.FRIEND_TIP_INPUT_CHAR_NAME,PopUpMananger.stage);
         }
         else
         {
            _loc3_ = new FriendPaneEvent(FriendPaneEvent.REMOVE_FRIEND);
            _loc3_.friendId = param2.id;
            EventManager.dispatchEvent(_loc3_);
            FriendChatManage.getInstance().closeChat(_loc3_.friendId);
         }
      }
      
      public function update() : void
      {
         switch(this._curType)
         {
            case TYPE_LIKEMAN:
               this._tabLink = this.showTab(this._tabLink,FriendTabLink) as FriendTabLink;
               this.hideTab(this._tabList);
               this.hideTab(this._tabLast);
               this.hideTab(this._tabChouRen);
               this.hideTab(this._tabShitu);
               this._tabLink.update();
               break;
            case TYPE_LASTLINK:
               this._tabLast = this.showTab(this._tabLast,FriendTabLast) as FriendTabLast;
               this.hideTab(this._tabList);
               this.hideTab(this._tabLink);
               this.hideTab(this._tabChouRen);
               this.hideTab(this._tabShitu);
               this._tabLast.update();
               break;
            case TYPE_BLACKLIST:
               this._tabList = this.showTab(this._tabList,FriendTabList) as FriendTabList;
               this.hideTab(this._tabLast);
               this.hideTab(this._tabLink);
               this.hideTab(this._tabChouRen);
               this.hideTab(this._tabShitu);
               this._tabList.update();
               break;
            case TYPE_CHOU_REN:
               this._tabChouRen = this.showTab(this._tabChouRen,ChouRenTab) as ChouRenTab;
               this.hideTab(this._tabLast);
               this.hideTab(this._tabLink);
               this.hideTab(this._tabList);
               this.hideTab(this._tabShitu);
               this._tabChouRen.update();
               break;
            case TYPE_TEACHER_PRENTICE:
               this._tabShitu = this.showTab(this._tabShitu,ShituList) as ShituList;
               this.hideTab(this._tabLast);
               this.hideTab(this._tabLink);
               this.hideTab(this._tabList);
               this.hideTab(this._tabChouRen);
               this._tabShitu.update();
         }
      }
      
      private function __conDel2Friend(param1:String, param2:BuddyMemeber) : void
      {
         var _loc3_:FriendPaneEvent = null;
         if(param1 == null)
         {
            return;
         }
         if(param1 == "")
         {
            MDialog.showMessageDialog(CN.FRIEND_TIP_INPUT_CHAR_NAME,PopUpMananger.stage);
         }
         else
         {
            _loc3_ = new FriendPaneEvent(FriendPaneEvent.DELLAST_FRIEND);
            _loc3_.friendId = param2.id;
            EventManager.dispatchEvent(_loc3_);
         }
      }
      
      public function get curTabType() : int
      {
         return this._curType;
      }
      
      private function filtrateTabBtn() : void
      {
         var _loc1_:int = 0;
         if(Config.SHITU_OFF)
         {
            _loc1_ = this.tabBtnIndexs.indexOf(TYPE_TEACHER_PRENTICE);
            if(_loc1_ != -1)
            {
               this._tabBtnNameS.splice(_loc1_,1);
               this.tabBtnIndexs.splice(_loc1_,1);
            }
         }
      }
      
      private function onMouseHand(param1:Event) : void
      {
         if(API.ui.content.selectPlayerWindow)
         {
            API.ui.content.selectPlayerWindow.remove();
         }
         this.setType(this.tabBtnIndexs[this._tabBar.selectedIndex]);
      }
      
      private function onDeletePeiOu() : void
      {
         MDialog.showMessageDialog(LangUtil.get("FRIEND_DELETE_PEIOU"),stage);
      }
      
      override protected function drawWindowLayout() : void
      {
         super.drawWindowLayout();
         if(!_contentBg)
         {
            _contentBg = new MYellow_background();
            _contentBg.y = 38;
            _contentBg.x = UIConfig.CONTENT_GAP;
            addChild(_contentBg);
         }
         _contentBg.width = _width - UIConfig.CONTENT_GAP * 2;
         _contentBg.height = _height - 73;
      }
      
      private function showTab(param1:DisplayObject, param2:Class) : DisplayObject
      {
         if(!param1)
         {
            param1 = new param2();
            param1.x = 13;
            param1.y = 65;
         }
         if(!param1.parent)
         {
            addChild(param1);
         }
         return param1;
      }
      
      public function daTanResult(param1:Object) : void
      {
         if(this._daTanView)
         {
            this._daTanView.updateDaTanView(param1);
         }
      }
      
      private function daTanPlayer(param1:Object) : void
      {
         API.client.Friend_requestFindEnemy(param1.id);
      }
      
      private function deletePlayerFromHeiMingDan(param1:String, param2:BuddyMemeber) : void
      {
         var _loc3_:FriendPaneEvent = null;
         if(param1 == null)
         {
            return;
         }
         if(param1 == "")
         {
            MDialog.showMessageDialog(CN.FRIEND_TIP_INPUT_CHAR_NAME,PopUpMananger.stage);
         }
         else
         {
            _loc3_ = new FriendPaneEvent(FriendPaneEvent.DEL_FROM_LIST);
            _loc3_.friendId = param2.id;
            EventManager.dispatchEvent(_loc3_);
         }
      }
      
      override public function initWindow() : void
      {
         super.initWindow();
         title = CN.FRIEND;
         this._tabBtnNameS = [CN.FRIEND_TAB_LINKMAN,LangUtil.get("FRIEND_TAB_SHITU"),CN.FRIEND_TAB_CHOU_REN,CN.FRIEND_TAB_BACKLIST,CN.FRIEND_TAB_LAST];
         this.filtrateTabBtn();
         this._tabBar = new TabButtonBar(MTabButtonF);
         this._tabBar.x = 18;
         this._tabBar.y = 45;
         this._tabBar.dataProvider = this._tabBtnNameS;
         addChild(this._tabBar);
         this._tabBar.addEventListener(TabButtonBar.SELECTED_BUTTON,this.onMouseHand,false,0,true);
         addEventListener(MPopupMenuEvent.UI_MENU_ITEM_CLICK,this.onMenuHand);
         this._tabBar.selectedIndex = 0;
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
         if(API.ui.content.selectPlayerWindow)
         {
            API.ui.content.setDOShow2(API.ui.content.selectPlayerWindow,false);
            API.ui.content.selectPlayerWindow.x -= this.x;
            API.ui.content.selectPlayerWindow.y -= this.y;
            this.addChild(API.ui.content.selectPlayerWindow);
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
         if(API.ui.content.selectPlayerWindow)
         {
            if(API.ui.content.selectPlayerWindow.parent)
            {
               API.ui.content.selectPlayerWindow.parent.removeChild(API.ui.content.selectPlayerWindow);
            }
            API.ui.content.selectPlayerWindow.x += this.x;
            API.ui.content.selectPlayerWindow.y += this.y;
            API.ui.content.setDOShow2(API.ui.content.selectPlayerWindow,true);
         }
      }
      
      private function deleteChouRen(param1:String, param2:BuddyMemeber) : void
      {
         var _loc3_:int = 0;
         if(param1 == null)
         {
            return;
         }
         if(param1 == "")
         {
            MDialog.showMessageDialog(CN.FRIEND_TIP_INPUT_CHAR_NAME,PopUpMananger.stage);
         }
         else
         {
            _loc3_ = param2.id;
            API.client.Friend_requestDeleteEnemy(_loc3_);
         }
      }
      
      private function onMenuHand(param1:MPopupMenuEvent) : void
      {
         var _loc3_:MDialog = null;
         var _loc4_:ChatEvent = null;
         var _loc5_:TroopWindowEvent = null;
         var _loc6_:Object = null;
         var _loc7_:FriendPaneEvent = null;
         param1.stopImmediatePropagation();
         var _loc2_:BuddyMemeber = param1.object as BuddyMemeber;
         switch(param1.itemText)
         {
            case CN.ZENGHUA:
               MarryTableManager.getInstance().openMarryZengHuaWindow(_loc2_.id,_loc2_.name,_loc2_.face,_loc2_.level);
               break;
            case CN.FRIEND_QUERY:
               if(!_loc2_.isOnline)
               {
                  API.ui.addNotice(CN.ON_LINE_PLAYER);
               }
               API.ui.clickCharacter(_loc2_.id);
               break;
            case CN.FRIEND_CHAT:
               if(_loc2_.isOnline)
               {
                  FriendChatManage.getInstance().openChat(_loc2_.id,_loc2_.name);
               }
               else
               {
                  API.ui.addNotice(CN.ON_LINE_PLAYER);
               }
               break;
            case CN.FRIEND_PRIVATE:
               _loc4_ = new ChatEvent(ChatEvent.CHECK_ONLINE);
               _loc4_.playName = _loc2_.name;
               EventManager.dispatchEvent(_loc4_);
               break;
            case CN.FRIEND_TEAM:
               _loc5_ = new TroopWindowEvent(TroopWindowEvent.INVITE);
               _loc5_.charName = _loc2_.name;
               EventManager.dispatchEvent(_loc5_);
               break;
            case CN.FRIEND_MOVE:
               _loc3_ = MDialog.showInputDialog(CN.FRIEND_CONG_BLACKLIST_YICHU,PopUpMananger.stage,this.deletePlayerFromHeiMingDan,_loc2_.name,true,false,_loc2_);
               _loc3_.input.textField.type = TextFieldType.DYNAMIC;
               break;
            case CN.FRIEND_DEL:
               if(this._curType == TYPE_LIKEMAN)
               {
                  if(_loc2_.isPeiOu)
                  {
                     this.onDeletePeiOu();
                     return;
                  }
                  _loc3_ = MDialog.showInputDialog(CN.FRIEND_SHANCHU_LIANXIREN,PopUpMananger.stage,this.__conDelFriend,_loc2_.name,true,false,_loc2_);
                  _loc3_.input.textField.type = TextFieldType.DYNAMIC;
               }
               else if(this._curType == TYPE_LASTLINK)
               {
                  if(_loc2_.isPeiOu)
                  {
                     this.onDeletePeiOu();
                     return;
                  }
                  _loc3_ = MDialog.showInputDialog(CN.FRIEND_SHANCHU_ZUIJIN_LIANXIREN,PopUpMananger.stage,this.__conDel2Friend,_loc2_.name,true,false,_loc2_);
                  _loc3_.input.textField.type = TextFieldType.DYNAMIC;
               }
               else if(this._curType == TYPE_CHOU_REN)
               {
                  _loc3_ = MDialog.showInputDialog(CN.FRIEND_CHOUHEN_QINGLING,PopUpMananger.stage,this.deleteChouRen,_loc2_.name,true,false,_loc2_);
                  _loc3_.input.textField.type = TextFieldType.DYNAMIC;
               }
               break;
            case CN.FRIEND_BLACK:
               if(_loc2_.isPeiOu)
               {
                  this.onDeletePeiOu();
                  return;
               }
               _loc3_ = MDialog.showInputDialog(CN.FRIEND_YIRU_BLACKLIST,PopUpMananger.stage,this.__conBlackFriend,_loc2_.name,true,false,_loc2_);
               _loc3_.input.textField.type = TextFieldType.DYNAMIC;
               break;
            case CN.FRIEND_SHOP:
               API.ui.viewStall(_loc2_.id);
               break;
            case CN.FRIEND_DA_TAN:
               _loc6_ = new Object();
               _loc6_.id = _loc2_.id;
               _loc6_.channelId = _loc2_.channelId;
               _loc6_.name = _loc2_.name;
               _loc6_.level = _loc2_.level;
               _loc6_.face = _loc2_.face;
               this._daTanView = MPromptWindow.popupDaTanPlayerWindow(_loc6_,this.daTanPlayer,null);
               break;
            case CN.TROOP_MENU_ADD_FRIEND:
               _loc7_ = new FriendPaneEvent(FriendPaneEvent.ADD_FRIEND);
               _loc7_.friendName = _loc2_.name;
               _loc7_.friendId = _loc2_.id;
               EventManager.dispatchEvent(_loc7_);
               break;
            case LangUtil.get("ZHUCHU_SHIMEN"):
               API.client.Tutor_requestLeaveStudent(_loc2_.id);
         }
      }
      
      override public function get height() : Number
      {
         return background.height;
      }
      
      private function __conBlackFriend(param1:String, param2:BuddyMemeber) : void
      {
         if(param1 == null)
         {
            return;
         }
         if(param1 == "")
         {
            MDialog.showMessageDialog(CN.FRIEND_TIP_INPUT_CHAR_NAME,PopUpMananger.stage);
         }
         else
         {
            FriendChatManage.getInstance().addMemberToBlackList(param2.id);
         }
      }
      
      public function setType(param1:uint) : void
      {
         this._curType = param1;
         this._tabBar.selectedIndex = this.tabBtnIndexs.indexOf(this._curType);
         this.update();
      }
   }
}

