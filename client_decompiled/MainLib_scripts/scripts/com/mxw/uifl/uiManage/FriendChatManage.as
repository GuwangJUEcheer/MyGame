package com.mxw.uifl.uiManage
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.data.chat.ChatTextInfo;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.buddy.BuddyListData;
   import com.mxw.uifl.chat.FriendChatWindow;
   import com.mxw.uifl.controls.CueGird;
   import com.mxw.uifl.events.FriendPaneEvent;
   import flash.utils.Dictionary;
   
   public class FriendChatManage
   {
      
      private static var _friendChat:FriendChatManage = null;
      
      public static var id:int = 0;
      
      private var _msgPane:Array = new Array();
      
      public var buddyData:BuddyListData;
      
      private var _dic:Dictionary = new Dictionary();
      
      public function FriendChatManage()
      {
         super();
         this.buddyData = new BuddyListData();
         API.dataCenter.friendListData = this.buddyData;
      }
      
      public static function getInstance() : FriendChatManage
      {
         if(_friendChat == null)
         {
            _friendChat = new FriendChatManage();
         }
         return _friendChat;
      }
      
      public function cleanChat(param1:int) : void
      {
         var _loc2_:FriendChatWindow = this._dic[param1];
         if(_loc2_)
         {
            _loc2_.cleanChat();
         }
      }
      
      public function openChat(param1:int, param2:String) : void
      {
         var _loc3_:FriendChatWindow = this._dic[param1];
         if(_loc3_)
         {
            if(!_loc3_.parent)
            {
               _loc3_.update();
            }
         }
         else
         {
            _loc3_ = new FriendChatWindow(param1,param2);
            this._dic[param1] = _loc3_;
            _loc3_.setLocationCenter();
         }
         API.ui.content.setDOShow2(_loc3_,true);
      }
      
      public function isEnemy(param1:int) : Boolean
      {
         var _loc2_:Array = null;
         var _loc3_:int = 0;
         if(Boolean(this.buddyData.friendList.entrylist) && Boolean(this.buddyData.friendList.entrylist.ENEMY))
         {
            _loc2_ = this.buddyData.friendList.entrylist.ENEMY;
            _loc3_ = 0;
            while(_loc3_ < _loc2_.length)
            {
               if(_loc2_[_loc3_].charId == param1)
               {
                  return true;
               }
               _loc3_++;
            }
         }
         return false;
      }
      
      public function onFriend_updateFriendEntry(param1:Object) : void
      {
         var _loc2_:Array = this.getNowFriendAry();
         if(this.buddyData.updatePlayerDegree(param1))
         {
            if(param1.friendType == "FRIEND")
            {
               API.ui.addNotice(CN.replaceString(CN.FRIEND_CHAT_MANAGER_ONFRIEND,this.buddyData.getNameFromID(param1.charId)));
            }
         }
         this.updateFriendView();
         var _loc3_:Array = this.getNowFriendAry();
         this.updateFriendStat(_loc2_);
         this.updateFriendStat(_loc3_);
      }
      
      private function updateFriendView() : void
      {
         if(API.ui.content.friendWindow)
         {
            API.ui.content.friendWindow.update();
         }
      }
      
      public function addRecentMember(param1:int) : void
      {
         var _loc2_:Array = this.getNowFriendAry();
         if(this.buddyData.addRecentMember(param1))
         {
            this.updateFriendView();
         }
         var _loc3_:Array = this.getNowFriendAry();
         this.updateFriendStat(_loc2_);
         this.updateFriendStat(_loc3_);
      }
      
      public function openMsg() : Boolean
      {
         var _loc1_:ChatTextInfo = null;
         if(this._msgPane.length > 0)
         {
            _loc1_ = this._msgPane.shift();
            this.openChat(_loc1_.charIdFrom,_loc1_.chatInfo.name);
            if(this._msgPane.length == 0)
            {
               API.ui.content.menuPane.hideMsg();
            }
            return true;
         }
         return false;
      }
      
      private function isMsgSave(param1:int) : Boolean
      {
         var _loc2_:int = int(this._msgPane.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            if(this._msgPane[_loc3_].charIdFrom == param1)
            {
               return true;
            }
            _loc3_++;
         }
         return false;
      }
      
      public function onFriend_chatWithFriend(param1:Object) : void
      {
         var _loc2_:ChatTextInfo = new ChatTextInfo();
         _loc2_.charIdFrom = param1.friendId;
         _loc2_.date = new Date();
         _loc2_.tag = param1.tag;
         _loc2_.text = param1.text;
         _loc2_.chatInfo = param1.friendInfo;
         this.addMsg(_loc2_);
      }
      
      public function onFriend_acceptFriendApply(param1:Object) : void
      {
      }
      
      public function addMsg(param1:ChatTextInfo) : void
      {
         var _loc2_:FriendChatWindow = this._dic[param1.charIdFrom];
         if(_loc2_)
         {
            if(_loc2_.parent)
            {
               _loc2_.addMsg(param1);
            }
            else
            {
               _loc2_.addMsgData(param1);
               if(!this.isMsgSave(param1.charIdFrom))
               {
                  this._msgPane.push(param1);
               }
               API.ui.content.menuPane.showMsg();
            }
         }
         else
         {
            _loc2_ = new FriendChatWindow(param1.charIdFrom,param1.chatInfo.name);
            _loc2_.setLocationCenter();
            _loc2_.addMsgData(param1);
            this._dic[param1.charIdFrom] = _loc2_;
            if(!this.isMsgSave(param1.charIdFrom))
            {
               this._msgPane.push(param1);
            }
            API.ui.content.menuPane.showMsg();
         }
      }
      
      private function getNowFriendAry() : Array
      {
         var _loc2_:Array = null;
         var _loc3_:int = 0;
         var _loc1_:Array = [];
         if(Boolean(this.buddyData) && Boolean(this.buddyData.friendList) && Boolean(this.buddyData.friendList.entrylist) && Boolean(this.buddyData.friendList.entrylist.FRIEND))
         {
            _loc2_ = this.buddyData.friendList.entrylist.FRIEND;
            _loc3_ = 0;
            while(_loc3_ < _loc2_.length)
            {
               _loc1_.push(_loc2_[_loc3_].charId);
               _loc3_++;
            }
         }
         return _loc1_;
      }
      
      public function onFriend_updateFriendList(param1:Object) : void
      {
         var _loc2_:Array = this.getNowFriendAry();
         this.buddyData.friendList = param1;
         this.updateFriendView();
         var _loc3_:Array = this.getNowFriendAry();
         this.updateFriendStat(_loc2_);
         this.updateFriendStat(_loc3_);
      }
      
      public function isBlackMember(param1:int) : Boolean
      {
         var _loc2_:Array = null;
         var _loc3_:int = 0;
         if(Boolean(this.buddyData.friendList.entrylist) && Boolean(this.buddyData.friendList.entrylist.BANNED))
         {
            _loc2_ = this.buddyData.friendList.entrylist.BANNED;
            _loc3_ = 0;
            while(_loc3_ < _loc2_.length)
            {
               if(_loc2_[_loc3_].charId == param1)
               {
                  return true;
               }
               _loc3_++;
            }
         }
         return false;
      }
      
      public function closeChat(param1:int) : void
      {
         var _loc2_:FriendChatWindow = this._dic[param1];
         if(_loc2_)
         {
            _loc2_.cleanAndDestory();
            delete this._dic[param1];
         }
      }
      
      public function onFriend_addFriendApply(param1:Object) : void
      {
         CueManage.getInstance().addMsg(CueGird.TYPE_FRIEND,{
            "id":param1.charId,
            "name":param1.name
         });
      }
      
      public function resize() : void
      {
         var _loc1_:* = undefined;
         var _loc2_:FriendChatWindow = null;
         for(_loc1_ in this._dic)
         {
            _loc2_ = this._dic[_loc1_];
            _loc2_.setLocationCenter();
         }
      }
      
      public function onFriend_removeFriendEntry(param1:Object) : void
      {
         var _loc2_:Array = this.getNowFriendAry();
         this.buddyData.deletePlayer(param1);
         this.updateFriendView();
         var _loc3_:Array = this.getNowFriendAry();
         this.updateFriendStat(_loc2_);
         this.updateFriendStat(_loc3_);
      }
      
      public function addMemberToBlackList(param1:int) : void
      {
         var _loc2_:FriendPaneEvent = new FriendPaneEvent(FriendPaneEvent.BLACK_FRIEND);
         _loc2_.friendId = param1;
         EventManager.dispatchEvent(_loc2_);
         FriendChatManage.getInstance().closeChat(param1);
      }
      
      public function onFriend_updateFriendInfo(param1:Object) : void
      {
         var _loc2_:Array = this.getNowFriendAry();
         this.buddyData.updatePlayerInfo(param1);
         this.updateFriendView();
         var _loc3_:Array = this.getNowFriendAry();
         this.updateFriendStat(_loc2_);
         this.updateFriendStat(_loc3_);
      }
      
      public function onFriend_findEnemyResult(param1:Object) : void
      {
         if(API.ui.content.friendWindow)
         {
            API.ui.content.friendWindow.daTanResult(param1);
         }
      }
      
      private function updateFriendStat(param1:Array) : void
      {
         var _loc2_:int = 0;
         while(_loc2_ < param1.length)
         {
            API.characterHandler.updateCharState(param1[_loc2_]);
            _loc2_++;
         }
      }
      
      public function isPlayerMyFriend(param1:int) : Boolean
      {
         var _loc2_:Array = null;
         var _loc3_:int = 0;
         var _loc4_:Object = null;
         if(Boolean(this.buddyData) && Boolean(this.buddyData.friendList) && Boolean(this.buddyData.friendList.entrylist) && Boolean(this.buddyData.friendList.entrylist.FRIEND))
         {
            _loc2_ = this.buddyData.friendList.entrylist.FRIEND;
            if(Boolean(_loc2_) && _loc2_.length > 0)
            {
               _loc3_ = 0;
               while(_loc3_ < _loc2_.length)
               {
                  _loc4_ = _loc2_[_loc3_];
                  if(param1 == _loc4_.charId)
                  {
                     return true;
                  }
                  _loc3_++;
               }
            }
            return false;
         }
         return false;
      }
   }
}

