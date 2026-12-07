package com.mxw.uifl.controls.friends
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.events.FriendPaneEvent;
   import com.mxw.uifl.uiManage.FriendChatManage;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   
   public class FriendTabList extends Sprite
   {
      
      private var _listGird:FriendGird;
      
      private var _btnAdd:MButton3;
      
      public function FriendTabList()
      {
         super();
         this.init();
      }
      
      private function init() : void
      {
         this._listGird = new FriendGird(FriendWindow2.TYPE_BLACKLIST);
         this.addChild(this._listGird);
         this._btnAdd = new MButtonF();
         this._btnAdd.text = CN.FRIEND_SWEETEN;
         this._btnAdd.x = this.width - this._btnAdd.width - 30;
         this._btnAdd.y = 276;
         this.addChild(this._btnAdd);
         this.addChild(this._listGird);
         this._btnAdd.addEventListener(MouseEvent.CLICK,this.onClickHand);
      }
      
      private function __confirmAddFriend(param1:Object) : void
      {
         var _loc2_:FriendPaneEvent = null;
         if(param1.charName == null)
         {
            return;
         }
         if(param1.charName == "")
         {
            MDialog.showMessageDialog(CN.FRIEND_TIP_INPUT_CHAR_NAME,PopUpMananger.stage);
         }
         else
         {
            _loc2_ = new FriendPaneEvent(FriendPaneEvent.BLACK_ADD,true);
            _loc2_.friendName = param1.charName;
            _loc2_.friendId = param1.charId;
            EventManager.dispatchEvent(_loc2_);
            FriendChatManage.getInstance().closeChat(_loc2_.friendId);
         }
      }
      
      public function update() : void
      {
         this._listGird.setData(API.dataCenter.friendListData.blackListArr);
      }
      
      private function onClickHand(param1:MouseEvent) : void
      {
         API.ui.content.reverseDisplay(UIConfig.SELECT_PLAYER_WINDOW_F);
         if(API.ui.content.selectPlayerWindow)
         {
            API.ui.content.selectPlayerWindow.setMultifunctionalBtnText(CN.FRIEND_ADD_BLACKLIST);
            API.ui.content.selectPlayerWindow.searchType = 1;
            API.ui.content.selectPlayerWindow.bactHandler(this.__confirmAddFriend);
         }
      }
   }
}

