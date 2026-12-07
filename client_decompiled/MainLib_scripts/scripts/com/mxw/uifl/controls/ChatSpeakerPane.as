package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MPopupMenu;
   import com.mxw.uifl.base.controls.MTextSprite;
   import com.mxw.uifl.base.events.MPopupMenuEvent;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.chat.ChatType;
   import com.mxw.uifl.controls.familly.FamillyManager;
   import com.mxw.uifl.controls.friends.ShituList;
   import com.mxw.uifl.events.ChatEvent;
   import com.mxw.uifl.events.FriendPaneEvent;
   import com.mxw.uifl.events.TradeWindowEvent;
   import com.mxw.uifl.events.TroopWindowEvent;
   import com.mxw.uifl.utils.ChatUtil;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.geom.Point;
   import flash.text.TextFieldType;
   import flash.utils.Timer;
   import flash.utils.clearTimeout;
   import flash.utils.getTimer;
   import flash.utils.setTimeout;
   
   public class ChatSpeakerPane extends Sprite
   {
      
      private static const MAX_COUNT:int = 3;
      
      private var contentPane:Sprite;
      
      private var worldclicky:Number;
      
      private var speakerTimer:Timer;
      
      private var worldclickx:Number;
      
      private var msgId:int = 0;
      
      private var overdueTime:int = 30000;
      
      private var _playId:int;
      
      private var _tempLinkDown:Boolean = false;
      
      private var clickTimeOut:int = -1;
      
      private var popupMenu:MPopupMenu;
      
      private var background:Sprite;
      
      private var itmeName:String;
      
      private var htmlArr:Array = [];
      
      private var chatRecord:Array;
      
      private var msgTroop:Array;
      
      private var _tag:Array = [];
      
      private var showMsgTimer:Timer;
      
      private var curBox:MTextSprite;
      
      private var curPopupMenuCharName:String;
      
      private var menuNameArr:Array = [];
      
      public function ChatSpeakerPane()
      {
         super();
         this.createUI();
         this.init();
      }
      
      private function putMsgIntoTroop(param1:Object) : void
      {
         this.msgTroop.push(param1);
         if(!this.showMsgTimer)
         {
            this.showMsgTimer = new Timer(400);
            this.showMsgTimer.addEventListener(TimerEvent.TIMER,this.__onTick,false,0,true);
            this.showMsgTimer.start();
         }
      }
      
      public function removePopupMenu() : void
      {
         if(this.popupMenu)
         {
            this.popupMenu.destroy();
            this.popupMenu = null;
         }
      }
      
      private function init() : void
      {
         this.chatRecord = [];
         this.msgTroop = [];
         this.speakerTimer = new Timer(1000);
      }
      
      private function onCharMenuClick(param1:MPopupMenuEvent) : void
      {
         var _loc2_:MDialog = null;
         var _loc3_:ChatEvent = null;
         var _loc4_:TroopWindowEvent = null;
         var _loc5_:TradeWindowEvent = null;
         switch(param1.itemText)
         {
            case CN.POPUP_FRIEND:
               _loc2_ = MDialog.showInputDialog(CN.FRIEND_TIP_INPUT_FRIEND_NAME,PopUpMananger.stage,this.__confirmAddFriend,this.curPopupMenuCharName,true,false,this._playId);
               _loc2_.input.textField.type = TextFieldType.DYNAMIC;
               break;
            case CN.POPUP_PRIVATE:
               _loc3_ = new ChatEvent(ChatEvent.CHECK_ONLINE);
               _loc3_.playName = this.curPopupMenuCharName;
               EventManager.dispatchEvent(_loc3_);
               break;
            case CN.POPUP_TEAM:
               _loc4_ = new TroopWindowEvent(TroopWindowEvent.INVITE);
               _loc4_.charName = this.curPopupMenuCharName;
               EventManager.dispatchEvent(_loc4_);
               break;
            case CN.POPUP_QUERY:
               API.ui.clickCharacter(this._playId);
               break;
            case CN.USER_INFO_BTN_TRADE_INVITE:
               _loc5_ = new TradeWindowEvent(TradeWindowEvent.TRADE_INVITE);
               _loc5_.charId = this._playId;
               EventManager.dispatchEvent(_loc5_);
               break;
            case CN.POPUP_JIAZU:
               FamillyManager.getInstance().invateToJoinFamilly(this._playId);
               break;
            case CN.SELECT_TANWEI:
               API.ui.viewStall(this._playId);
               break;
            case CN.SEND_QIUHUN:
               SwitchController.requestWedding(this._playId);
               break;
            case LangUtil.get("BAISHI_TEXT"):
               API.client.Tutor_requestApplyTutor(this._playId);
               break;
            case LangUtil.get("SHOUTU_TEXT"):
               API.client.Tutor_requestApplyStudent(this._playId);
         }
         this.curPopupMenuCharName = "";
         this.removePopupMenu();
      }
      
      private function exeClickChatPane() : void
      {
         clearTimeout(this.clickTimeOut);
         this.clickTimeOut = -1;
         if(!this._tempLinkDown)
         {
            API.world.globalClick(this.worldclickx,this.worldclicky);
         }
         else
         {
            this._tempLinkDown = false;
         }
      }
      
      private function createUI() : void
      {
         this.background = new ChatPane_backgroundF();
         this.background.width = 278;
         this.background.height = 25;
         addChild(this.background);
         this.contentPane = new Sprite();
         this.contentPane.x = this.contentPane.y = 3;
         this.background.addChild(this.contentPane);
         y = -this.background.height - 1;
         this.background.addEventListener(MouseEvent.MOUSE_OVER,this.onMouseOver);
         this.background.addEventListener(MouseEvent.MOUSE_OUT,this.onMouseOut);
         this.background.addEventListener(MouseEvent.MOUSE_DOWN,this.onMouseClickChatPane);
      }
      
      private function __overTextHandler(param1:ChatEvent) : void
      {
         this.curBox = null;
         var _loc2_:MTextSprite = MTextSprite(param1.target);
         this.curBox = _loc2_;
         this.curBox.addEventListener(MouseEvent.MOUSE_MOVE,this.mouse_move);
      }
      
      private function getNextY() : int
      {
         var _loc3_:DisplayObject = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc1_:int = this.contentPane.numChildren;
         var _loc2_:int = 0;
         if(this.contentPane.numChildren >= MAX_COUNT)
         {
            _loc3_ = this.contentPane.getChildAt(0);
            _loc4_ = _loc3_.height;
            this.contentPane.removeChildAt(0);
            _loc1_ = this.contentPane.numChildren;
            _loc5_ = 0;
            while(_loc5_ < _loc1_)
            {
               this.contentPane.getChildAt(_loc5_).y = this.contentPane.getChildAt(_loc5_).y - _loc4_;
               _loc5_++;
            }
         }
         if(_loc1_ > 0)
         {
            _loc5_ = 0;
            while(_loc5_ < _loc1_)
            {
               _loc2_ += this.contentPane.getChildAt(_loc5_).height;
               _loc5_++;
            }
         }
         return _loc2_;
      }
      
      private function __clickTextHandler(param1:ChatEvent) : void
      {
         var _loc2_:Array = null;
         var _loc4_:Object = null;
         this._tempLinkDown = true;
         _loc2_ = param1.eventText.split("|");
         this._playId = MTextSprite(param1.target).data.playId;
         var _loc3_:int = int(MTextSprite(param1.target).data.level);
         if(_loc2_.length > 1)
         {
            switch(_loc2_[0])
            {
               case ChatUtil.EVENT_PLAYER:
                  this.removePopupMenu();
                  if(API.dataCenter.stats.level < ShituList.LIMIT_LEVEL && _loc3_ >= ShituList.LIMIT_LEVEL && !Config.SHITU_OFF)
                  {
                     this.menuNameArr = [CN.POPUP_FRIEND,CN.POPUP_BLACK2,CN.POPUP_PRIVATE,CN.POPUP_TEAM,CN.POPUP_QUERY,CN.USER_INFO_BTN_TRADE_INVITE,CN.POPUP_JIAZU,CN.SELECT_TANWEI,CN.SEND_QIUHUN,LangUtil.get("BAISHI_TEXT")];
                  }
                  else if(API.dataCenter.stats.level >= ShituList.LIMIT_LEVEL && _loc3_ < ShituList.LIMIT_LEVEL && !Config.SHITU_OFF)
                  {
                     this.menuNameArr = [CN.POPUP_FRIEND,CN.POPUP_BLACK2,CN.POPUP_PRIVATE,CN.POPUP_TEAM,CN.POPUP_QUERY,CN.USER_INFO_BTN_TRADE_INVITE,CN.POPUP_JIAZU,CN.SELECT_TANWEI,CN.SEND_QIUHUN,LangUtil.get("SHOUTU_TEXT")];
                  }
                  else
                  {
                     this.menuNameArr = [CN.POPUP_FRIEND,CN.POPUP_BLACK2,CN.POPUP_PRIVATE,CN.POPUP_TEAM,CN.POPUP_QUERY,CN.USER_INFO_BTN_TRADE_INVITE,CN.POPUP_JIAZU,CN.SELECT_TANWEI,CN.SEND_QIUHUN];
                  }
                  this.popupMenu = new MPopupMenu(this.menuNameArr);
                  this.popupMenu.x = PopUpMananger.stage.mouseX - 5;
                  this.popupMenu.y = PopUpMananger.stage.mouseY - this.popupMenu.height + 5;
                  this.popupMenu.addEventListener(MPopupMenuEvent.UI_MENU_ITEM_CLICK,this.onCharMenuClick);
                  this.curPopupMenuCharName = _loc2_[1];
                  if(PopUpMananger.stage)
                  {
                     PopUpMananger.stage.addChild(this.popupMenu);
                  }
                  break;
               case ChatUtil.EVENT_ITEM:
                  _loc4_ = this.searchShowItem(_loc2_[1],_loc2_[2],_loc2_[3]);
                  if(_loc4_)
                  {
                     API.ui.content.setItemInfoWindowData(_loc4_);
                  }
            }
         }
      }
      
      private function createMsgBox(param1:String, param2:*) : MTextSprite
      {
         var _loc3_:MTextSprite = new MTextSprite(260);
         _loc3_.width = 260;
         _loc3_.text = param1;
         _loc3_.tag = param2;
         _loc3_.addEventListener(ChatEvent.CHECK_ONLINE,this.__clickTextHandler);
         _loc3_.addEventListener(ChatEvent.CHECK_OVER,this.__overTextHandler);
         _loc3_.addEventListener(ChatEvent.CHECK_OUT,this.__outTextHandler);
         _loc3_.drawNow();
         return _loc3_;
      }
      
      private function __outTextHandler(param1:ChatEvent) : void
      {
         API.ui.content.removeItemInfoWindow(null);
         this.itmeName = null;
      }
      
      private function __check(param1:TimerEvent) : void
      {
         var _loc2_:Object = null;
         var _loc3_:int = 0;
         for each(_loc2_ in this.chatRecord)
         {
            if(getTimer() - _loc2_.timer > this.overdueTime)
            {
               _loc3_ = this.chatRecord.indexOf(_loc2_);
               this.chatRecord.splice(_loc3_,1);
               BaseUtil.removeAllChild(this.contentPane);
               this.addMoreMsgToContentPane(this.chatRecord);
            }
         }
         if(this.chatRecord.length == 0)
         {
            this.visible = false;
            this.speakerTimer.removeEventListener(TimerEvent.TIMER,this.__check);
            this.speakerTimer.stop();
            API.ui.content.chatPane.setSpeakPaneY();
         }
      }
      
      private function onMouseClickChatPane(param1:MouseEvent) : void
      {
         if(this.clickTimeOut != -1)
         {
            clearTimeout(this.clickTimeOut);
            this.clickTimeOut = -1;
         }
         this.worldclickx = API.world.mouseX;
         this.worldclicky = API.world.mouseY;
         this.clickTimeOut = setTimeout(this.exeClickChatPane,100);
      }
      
      private function __confirmAddFriend(param1:String, param2:int) : void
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
         else if(API.dataCenter.friendListData.isFriend(param2))
         {
            MDialog.showMessageDialog(CN.FRIEND_TIP_CHAR_IS_FRIEND_ALREADY,PopUpMananger.stage);
         }
         else
         {
            _loc3_ = new FriendPaneEvent(FriendPaneEvent.ADD_FRIEND);
            _loc3_.groupName = "";
            _loc3_.friendName = param1;
            _loc3_.friendId = param2;
            EventManager.dispatchEvent(_loc3_);
         }
      }
      
      private function mouse_move(param1:MouseEvent) : void
      {
         var _loc15_:Object = null;
         var _loc2_:String = this.curBox.textField.text;
         var _loc3_:String = this.curBox.textField.htmlText;
         var _loc4_:Point = localToGlobal(new Point(mouseX,mouseY));
         var _loc5_:Point = this.curBox.textField.globalToLocal(_loc4_);
         var _loc6_:int = this.curBox.textField.getCharIndexAtPoint(_loc5_.x,_loc5_.y);
         var _loc7_:int = _loc2_.lastIndexOf("【",_loc6_);
         var _loc8_:int = _loc2_.lastIndexOf("】",_loc6_);
         if(_loc7_ == -1)
         {
            return;
         }
         if(_loc8_ != -1)
         {
            if(_loc7_ < _loc8_)
            {
               return;
            }
         }
         var _loc9_:int = _loc2_.indexOf("【",_loc6_);
         var _loc10_:int = _loc2_.indexOf("】",_loc6_);
         if(_loc10_ == -1)
         {
            return;
         }
         if(_loc9_ != -1)
         {
            if(_loc9_ < _loc10_)
            {
               return;
            }
         }
         var _loc11_:String = _loc2_.charAt(_loc6_);
         var _loc12_:int = _loc3_.length;
         var _loc13_:int = 0;
         while(_loc13_ < _loc12_)
         {
            if(_loc3_.charAt(_loc13_) == _loc11_)
            {
               this.htmlArr.push(_loc13_);
            }
            _loc13_++;
         }
         if(this.itmeName == _loc2_.substring(_loc7_,_loc10_ + 1))
         {
            return;
         }
         this.itmeName = _loc2_.substring(_loc7_,_loc10_ + 1);
         var _loc14_:Array = this.curBox.tag;
         for each(_loc15_ in _loc14_)
         {
            if(_loc15_.name == this.itmeName)
            {
               API.ui.content.setItemInfoWindowData(_loc15_);
            }
         }
      }
      
      private function addMoreMsgToContentPane(param1:Array) : void
      {
         var _loc2_:Object = null;
         for each(_loc2_ in param1)
         {
            this.addMsgToContentPane(_loc2_);
         }
      }
      
      public function setMsg(param1:String, param2:String, param3:String, param4:Boolean, param5:String = null, param6:* = null, param7:int = 0, param8:int = -1) : void
      {
         ++this.msgId;
         this._tag = param6;
         var _loc9_:String = ChatType.getChannelName(param1);
         var _loc10_:String = ChatUtil.formatMessage(this.msgId,param1,_loc9_,param2,param3,param4,param5,param6);
         var _loc11_:Object = {
            "recordId":this.msgId,
            "type":param1,
            "content":_loc10_,
            "recordTag":param6,
            "timer":getTimer(),
            "playId":param7,
            "level":param8
         };
         if(this.chatRecord.length >= 3)
         {
            this.chatRecord.shift();
         }
         this.chatRecord.push(_loc11_);
         this.putMsgIntoTroop(_loc11_);
         this.setupListener();
      }
      
      private function addMsgToContentPane(param1:Object) : void
      {
         var _loc2_:int = this.getNextY();
         var _loc3_:MTextSprite = this.createMsgBox(param1.content,this._tag);
         _loc3_.data = param1;
         _loc3_.y = _loc2_;
         this.contentPane.addChild(_loc3_);
         this.background.height = this.contentPane.height + 6;
         API.ui.content.chatPane.setSpeakPaneY();
      }
      
      private function setupListener() : void
      {
         if(!this.speakerTimer.hasEventListener(TimerEvent.TIMER))
         {
            this.speakerTimer.addEventListener(TimerEvent.TIMER,this.__check,false,0,true);
            this.speakerTimer.start();
         }
      }
      
      private function onMouseOut(param1:Event) : void
      {
         API.world.stopGlobalMouseCapture();
      }
      
      private function onMouseOver(param1:Event) : void
      {
         API.world.startGlobalMouseCapture();
      }
      
      private function __onTick(param1:TimerEvent) : void
      {
         if(this.msgTroop.length > 0)
         {
            this.addMsgToContentPane(this.msgTroop.shift());
         }
      }
      
      private function searchShowItem(param1:int, param2:int, param3:int) : Object
      {
         var _loc4_:Object = null;
         var _loc5_:Object = null;
         for each(_loc4_ in this.chatRecord)
         {
            if(_loc4_.recordId == param1)
            {
               for each(_loc5_ in _loc4_.recordTag as Array)
               {
                  if(_loc5_.id == param2 && _loc5_.position == param3)
                  {
                     return _loc5_;
                  }
               }
            }
         }
         return null;
      }
   }
}

