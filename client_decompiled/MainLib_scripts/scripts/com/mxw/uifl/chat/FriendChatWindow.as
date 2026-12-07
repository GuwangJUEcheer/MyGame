package com.mxw.uifl.chat
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.KeyCode;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.data.chat.ChatTextInfo;
   import com.mxw.game.client.Client;
   import com.mxw.game.client.DataCenter;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.controls.FaceWindow2;
   import com.mxw.uifl.events.ChatEvent;
   import com.mxw.uifl.uiManage.FriendChatManage;
   import com.mxw.uifl.utils.ChatUtil;
   import fl.containers.ScrollPane;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.KeyboardEvent;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.text.TextField;
   import flash.ui.Keyboard;
   import flash.utils.Timer;
   
   public class FriendChatWindow extends MWindow
   {
      
      private var _btnSend:MButton3;
      
      private var _playName:String = "";
      
      private var _msgData:Array = [];
      
      private var _inputText:TextField;
      
      private var _btnFace:FriendFaceBtn;
      
      private var _upBg:DisplayObject;
      
      private var _bg:DisplayObject;
      
      private var _scrollPannel:ScrollPane;
      
      private var _downBg:DisplayObject;
      
      private var _playID:int;
      
      private var facePattern:RegExp = /\[f(\d{1,})]/gim;
      
      private var _outPutChat:Sprite;
      
      private var _choseFace:FaceWindow2;
      
      public function FriendChatWindow(param1:int, param2:String)
      {
         super();
         isDestroy = false;
         this._playID = param1;
         this._playName = param2;
         this.initUI();
         this.initBtn();
         this.initTxt();
      }
      
      private function initTxt() : void
      {
         this._outPutChat = new Sprite();
         this.addChild(this._outPutChat);
         this._scrollPannel = new ScrollPane();
         this._scrollPannel.width = 228;
         this._scrollPannel.height = 140;
         this._scrollPannel.source = this._outPutChat;
         this._scrollPannel.x = 19;
         this._scrollPannel.y = 45;
         this._scrollPannel.horizontalScrollPolicy = "off";
         this.addChild(this._scrollPannel);
         this._inputText = new TextField();
         this._inputText.wordWrap = true;
         this._inputText.type = "input";
         this._inputText.textColor = 16777215;
         this._inputText.width = 228;
         this._inputText.height = 73;
         this._inputText.x = 18;
         this._inputText.y = 218;
         this.addChild(this._inputText);
         this._inputText.maxChars = ChatUtil.INPUT_MAX_CHARS;
         this._inputText.addEventListener(Event.CHANGE,this.__textInputChange);
         this._choseFace = new FaceWindow2();
         this._choseFace.isDestroy = false;
         this._choseFace.setDisptch(false);
         this._choseFace.x = this._btnFace.x + this._btnFace.width / 2;
         this._choseFace.y = this._btnFace.y - this._choseFace.height + this._btnFace.height / 2;
         this.addEventListener(ChatEvent.UI_INSERT_FACE,this.__onFaceClickHandler);
         this._inputText.addEventListener(KeyboardEvent.KEY_DOWN,this.__onKeyDown);
      }
      
      private function onSendMsg(param1:MouseEvent) : void
      {
         var _loc3_:ChatTextInfo = null;
         var _loc2_:String = ChatUtil.filterStr(this._inputText.text);
         if(_loc2_.length == 0)
         {
            return;
         }
         if(_loc2_.search(/\s*\S+/) != -1)
         {
            _loc3_ = new ChatTextInfo();
            _loc3_.charIdFrom = DataCenter.getInstance().stats.id;
            _loc3_.text = _loc2_;
            this.addMsg(_loc3_);
            FriendChatManage.getInstance().addRecentMember(this._playID);
            Client.getInstance().Friend_requestChatWithFriend(this._playID,_loc2_,null);
         }
         this._inputText.text = "";
      }
      
      private function onChatEvent(param1:ChatEvent) : void
      {
      }
      
      private function initUI() : void
      {
         closeBtn = new MWindowCloseBtnF();
         background = new MWindow_background();
         titleTextField = new TextField();
         background.width = 262;
         background.height = 330;
         this.addChild(background);
         this.addChild(titleTextField);
         this.addChild(closeBtn);
         title = CN.replaceString(CN.FRIENDCHAT_WINDOW_TITLE,this._playName);
         super.drawWindowLayout();
         this._bg = new MPane_background();
         this._bg.x = 5;
         this._bg.y = 33;
         this._bg.width = 252;
         this._bg.height = 265;
         this.addChild(this._bg);
         this._upBg = new MYellow_background();
         this._downBg = new MYellow_background();
         this._upBg.width = 237;
         this._upBg.height = 147;
         this._downBg.width = 237;
         this._downBg.height = 80;
         this._upBg.x = this._downBg.x = 13;
         this._upBg.y = 40;
         this._downBg.y = 212;
         this.addChild(this._upBg);
         this.addChild(this._downBg);
      }
      
      public function destroy() : void
      {
         super.onCloseBtnClick(null);
      }
      
      public function cleanChat() : void
      {
         while(this._outPutChat.numChildren > 0)
         {
            this._outPutChat.removeChildAt(0);
         }
         this.destroy();
      }
      
      private function __textInputChange(param1:Event) : void
      {
      }
      
      private function __onFaceClickHandler(param1:ChatEvent) : void
      {
         var _loc2_:Array = null;
         var _loc3_:int = 0;
         var _loc4_:String = null;
         var _loc5_:int = 0;
         if(this._inputText.text.length <= ChatUtil.INPUT_MAX_CHARS)
         {
            _loc2_ = this._inputText.text.match(this.facePattern);
            _loc3_ = 0;
            while(_loc3_ < _loc2_.length)
            {
               _loc4_ = _loc2_[_loc3_].substr(1,-2);
               _loc5_ = int(_loc4_.substr(1));
               if(_loc5_ < 1 && _loc5_ > ChatUtil.FACE_COUNT)
               {
                  _loc2_.splice(_loc3_,1);
               }
               _loc3_++;
            }
            if(_loc2_.length < ChatUtil.INSERT_FACE_MAX_COUNT)
            {
               ChatUtil.insertString("[" + param1.faceId + "]",this._inputText);
            }
            API.resetFocus(this._inputText);
         }
      }
      
      public function cleanAndDestory() : void
      {
         this._msgData = [];
         this.cleanChat();
         while(numChildren > 0)
         {
            removeChildAt(0);
         }
         this.destroy();
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         if(this._msgData.length == 0)
         {
            FriendChatManage.getInstance().closeChat(this._playID);
         }
         else
         {
            FriendChatManage.getInstance().cleanChat(this._playID);
         }
      }
      
      public function addMsg(param1:ChatTextInfo) : void
      {
         var _loc3_:int = 0;
         param1.date = new Date();
         this._msgData.push(param1);
         if(this._msgData.length > ChatUtil.DEFAULT_SHOW_CHAT_COUNT)
         {
            _loc3_ = ChatUtil.DEFAULT_SHOW_CHAT_COUNT * 0.1;
            _loc3_ = _loc3_ < 1 ? 1 : _loc3_;
            this._msgData.splice(0,_loc3_);
            while(this._outPutChat.numChildren > ChatUtil.DEFAULT_SHOW_CHAT_COUNT - _loc3_)
            {
               this._outPutChat.removeChildAt(0);
            }
            this.updateChatList();
         }
         var _loc2_:FriendChat = new FriendChat(param1);
         _loc2_.y = this._outPutChat.height;
         this._outPutChat.addChild(_loc2_);
         this._scrollPannel.update();
         this._scrollPannel.verticalScrollPosition = this._scrollPannel.maxVerticalScrollPosition;
      }
      
      override protected function onAddToStage(param1:Event) : void
      {
         super.onAddToStage(param1);
         API.resetFocus(this._inputText);
      }
      
      private function __onKeyDown(param1:KeyboardEvent) : void
      {
         if(param1.keyCode == KeyCode.KEY_ESC)
         {
            API.resetFocus();
            API.ui.content.escCloseWindow();
         }
         if(param1.keyCode == Keyboard.ENTER)
         {
            this.onSendMsg(null);
         }
         param1.stopImmediatePropagation();
      }
      
      public function addMsgData(param1:ChatTextInfo) : void
      {
         param1.date = new Date();
         this._msgData.push(param1);
      }
      
      private function initBtn() : void
      {
         this._btnSend = new MButtonF();
         this._btnSend.text = CN.FRIENDCHAT_SEND;
         this._btnSend.x = 193;
         this._btnSend.y = 301;
         this._btnSend.isScale9Grid = true;
         this.addChild(this._btnSend);
         this._btnSend.addEventListener(MouseEvent.CLICK,this.onSendMsg);
         this._btnFace = new FriendFaceBtn();
         this._btnFace.x = 206 - 18 + 42;
         this._btnFace.y = 192;
         this.addChild(this._btnFace);
         this._btnFace.addEventListener(MouseEvent.CLICK,this.onChooseFace);
      }
      
      private function onComHand(param1:TimerEvent) : void
      {
         param1.target.removeEventListener(TimerEvent.TIMER_COMPLETE,this.onComHand);
         this._scrollPannel.verticalScrollPosition = this._scrollPannel.maxVerticalScrollPosition;
      }
      
      private function onChooseFace(param1:MouseEvent) : void
      {
         if(this._choseFace.parent)
         {
            this.removeChild(this._choseFace);
         }
         else
         {
            this.addChild(this._choseFace);
         }
      }
      
      public function update() : void
      {
         var _loc3_:FriendChat = null;
         var _loc1_:int = 0;
         while(_loc1_ < this._msgData.length)
         {
            _loc3_ = new FriendChat(this._msgData[_loc1_]);
            _loc3_.y = this._outPutChat.height;
            this._outPutChat.addChild(_loc3_);
            _loc1_++;
         }
         this._scrollPannel.update();
         var _loc2_:Timer = new Timer(200,1);
         _loc2_.addEventListener(TimerEvent.TIMER_COMPLETE,this.onComHand);
         _loc2_.start();
      }
      
      private function updateChatList() : void
      {
         var _loc4_:FriendChat = null;
         var _loc1_:Number = 0;
         var _loc2_:int = this._outPutChat.numChildren;
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = this._outPutChat.getChildAt(_loc3_) as FriendChat;
            _loc4_.y = _loc1_;
            _loc1_ += _loc4_.height;
            _loc3_++;
         }
      }
   }
}

