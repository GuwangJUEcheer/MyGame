package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.KeyCode;
   import com.mxw.common.gameCommon.KeyDef;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.Util;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.chat.MessagePosition;
   import com.mxw.uifl.api.IChatPane;
   import com.mxw.uifl.base.controls.MButton2;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MPopupMenu;
   import com.mxw.uifl.base.controls.MScrollPannel;
   import com.mxw.uifl.base.controls.MTextSprite;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.events.MPopupMenuEvent;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.chat.ChatType;
   import com.mxw.uifl.controls.familly.FamillyManager;
   import com.mxw.uifl.controls.friends.ShituList;
   import com.mxw.uifl.controls.husong.HuSongQuestManager;
   import com.mxw.uifl.controls.marry.MarryTableManager;
   import com.mxw.uifl.controls.yiZhi.YiZhiManager;
   import com.mxw.uifl.events.ChatEvent;
   import com.mxw.uifl.events.FriendPaneEvent;
   import com.mxw.uifl.events.MenuEvent;
   import com.mxw.uifl.events.TradeWindowEvent;
   import com.mxw.uifl.events.TroopWindowEvent;
   import com.mxw.uifl.uiManage.FriendChatManage;
   import com.mxw.uifl.utils.ChatUtil;
   import com.mxw.uifl.utils.KeyUtil;
   import fl.controls.BaseButton;
   import fl.controls.LabelButton;
   import fl.controls.ScrollPolicy;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.FocusEvent;
   import flash.events.KeyboardEvent;
   import flash.events.MouseEvent;
   import flash.events.TextEvent;
   import flash.events.TimerEvent;
   import flash.geom.Point;
   import flash.system.IME;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.utils.Dictionary;
   import flash.utils.Timer;
   import flash.utils.clearTimeout;
   import flash.utils.getTimer;
   import flash.utils.setTimeout;
   
   public class ChatPane extends Sprite implements IChatPane
   {
      
      private static const WORLD_CHANNEL_TIME_CD:int = 5000;
      
      private static const RESIZE_HEIGHT:int = 200;
      
      public static const CHANNEL_BTN_NAME:String = "channelBtn";
      
      private var worldclickx:Number;
      
      private var worldclicky:Number;
      
      private var speakerPane:ChatSpeakerPane;
      
      private var tmpMsgIndex:int;
      
      private var isChangeChannel:Boolean = false;
      
      private var popupMenu:MPopupMenu;
      
      private var _timer:Timer;
      
      private var curLogIndex:int;
      
      private var msgTroop:Array;
      
      public var channelBtn:MButton2;
      
      private var showMsgTimer:Timer;
      
      private var position_dic:Dictionary;
      
      private var speakerItemId:int;
      
      private var facePattern:RegExp = /\[f(\d{1,})]/gim;
      
      private var lastMsgTime:Date;
      
      private var msgId:int = 0;
      
      private var regExpStr:String;
      
      public var tabBtn0:MButton3;
      
      public var tabBtn1:MButton3;
      
      public var tabBtn2:MButton3;
      
      public var tabBtn3:MButton3;
      
      public var tabBtn4:MButton3;
      
      public var tabBtn5:MButton3;
      
      private var selectedChannelName:String;
      
      private var _playId:int;
      
      private var clickTimeOut:int = -1;
      
      private var whisperCharName:String;
      
      private var arrowBtnShortcutKey:String = "";
      
      private var showItmeLog:Array;
      
      private var htmlArr:Array = [];
      
      private var lastMsgTime1:Date;
      
      public var faceBtn:MButton3;
      
      private var contentPane_dic:Dictionary;
      
      private var showItems:Array;
      
      private var tabBtns:Array;
      
      private var arrowBtnToolTip:MToolTipText;
      
      public var contentPane2:Sprite;
      
      public var contentPane3:Sprite;
      
      public var contentPane4:Sprite;
      
      public var contentPane5:Sprite;
      
      public var contentPane1:Sprite;
      
      private var _tag:Array = [];
      
      private var tmpMsg:Array;
      
      private var lastMsgTimeIterance:Date;
      
      private var selectedTabBtn:MButton3;
      
      private var channelMenu:MPopupMenu;
      
      private var _playFace:int;
      
      public var inputTextField:TextField;
      
      private var lastSendTime:int = -1;
      
      private var itmeName:String;
      
      private var _playLevel:int;
      
      private var _channelType:String;
      
      private var _playName:String;
      
      private var selectedChannelType:String;
      
      private var chatScrollPane:MScrollPannel;
      
      private var selectedGroupName:String;
      
      private var lastSendMsg:String = "";
      
      private var curBox:MTextSprite;
      
      private var menuNameArr:Array = [];
      
      private var myChatLog:Array;
      
      public var contentPane:Sprite;
      
      private var chatRecord1:Array;
      
      private var chatRecord2:Array;
      
      private var chatRecord3:Array;
      
      private var chatRecord4:Array;
      
      private var chatRecord5:Array;
      
      private var chatRecord6:Array;
      
      private var channels_dic:Dictionary;
      
      public var arrowBtn:MButton3;
      
      private var _tempLinkDown:Boolean = false;
      
      private var selectedWhisperRecord:Array;
      
      public var infoChannelBtn:MButton3;
      
      public var _realityHeight:int;
      
      private var itemInfoWindow:ItemInfoWindow;
      
      public var sendBtn:MButton3;
      
      public var chatBg:Sprite;
      
      private var shanArr:Dictionary;
      
      private var chatRecord:Array;
      
      private var curPopupMenuCharName:String;
      
      public function ChatPane()
      {
         var _loc2_:MButton3 = null;
         super();
         this.speakerPane = new ChatSpeakerPane();
         this.speakerPane.visible = false;
         addChild(this.speakerPane);
         this.shanArr = new Dictionary();
         this.tabBtns = [this.tabBtn0,this.tabBtn1,this.tabBtn2,this.tabBtn3,this.tabBtn4,this.tabBtn5];
         var _loc1_:int = int(this.tabBtns.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc1_)
         {
            _loc2_ = this.tabBtns[_loc3_];
            _loc2_.text = ChatType.TAB_CHANNELS[_loc3_];
            _loc2_.setAllStatsColor(14212326,15987700,14212326,14212326);
            _loc2_.textFilters = BaseUtil.getGlowFilter();
            _loc2_.width = UIConfig.btn_width_two;
            _loc2_.addEventListener(MouseEvent.CLICK,this.onTabBtnClick);
            _loc3_++;
         }
         this.arrowBtn.addEventListener(MouseEvent.CLICK,this.onArrowBtnClick,false,0,true);
         this.contentPane = new Sprite();
         this.contentPane1 = new Sprite();
         this.contentPane2 = new Sprite();
         this.contentPane3 = new Sprite();
         this.contentPane4 = new Sprite();
         this.contentPane5 = new Sprite();
         this.chatScrollPane = new MScrollPannel();
         this.chatScrollPane.x = 26;
         this.chatScrollPane.y = 7;
         this.chatScrollPane.width = 265;
         this.chatScrollPane.height = 144;
         this.chatScrollPane.source = this.contentPane;
         this.chatScrollPane.focusEnabled = false;
         this.chatScrollPane.horizontalScrollPolicy = ScrollPolicy.OFF;
         this.chatBg.addChild(this.chatScrollPane);
         this.channelBtn.width = UIConfig.btn_width_two;
         this.channelBtn.addEventListener(MouseEvent.CLICK,this.onChannelBtnClick,false,0,true);
         var _loc4_:TextFormat = new TextFormat();
         _loc4_.font = "Arial";
         this.inputTextField.setTextFormat(_loc4_);
         this.inputTextField.defaultTextFormat = _loc4_;
         this.inputTextField.maxChars = ChatUtil.INPUT_MAX_CHARS;
         this.inputTextField.addEventListener(Event.CHANGE,this.__textInputChange);
         this.arrowBtnToolTip = MToolTipText.createToolTip(PopUpMananger.stage,this.arrowBtn,CN.COMMON_EXPAND);
         MToolTipText.createToolTip(PopUpMananger.stage,this.channelBtn,CN.CHAT_BTN_CHANNEL_TIP);
         MToolTipText.createToolTip(PopUpMananger.stage,this.faceBtn,CN.CHAT_BTN_FACE_TIP);
         MToolTipText.createToolTip(PopUpMananger.stage,this.sendBtn,CN.CHAT_BTN_SEND);
         this.faceBtn.addEventListener(MouseEvent.CLICK,this.onFaceBtnClick);
         this.sendBtn.addEventListener(MouseEvent.CLICK,this.__sendMsg);
         this.selectedChannelType = ChatType.PUBLIC_CHAT;
         this.selectedChannelName = ChatType.getChannelName(ChatType.PUBLIC_CHAT);
         this.channelBtn.text = this.selectedChannelName;
         this.inputTextField.text = "";
         this.lastMsgTime = new Date();
         this.lastMsgTimeIterance = new Date();
         this.chatRecord = [];
         this.chatRecord1 = [];
         this.chatRecord2 = [];
         this.chatRecord3 = [];
         this.chatRecord4 = [];
         this.chatRecord5 = [];
         this.chatRecord6 = [];
         this.myChatLog = [];
         this.showItmeLog = [];
         this.selectedWhisperRecord = [];
         this.msgTroop = [];
         this.showItems = [];
         this.contentPane_dic = new Dictionary();
         this.contentPane_dic[ChatType.ZONGHE] = this.contentPane;
         this.contentPane_dic[ChatType.PUTONG] = this.contentPane1;
         this.contentPane_dic[ChatType.WHISPER] = this.contentPane2;
         this.contentPane_dic[ChatType.DUIWU] = this.contentPane3;
         this.contentPane_dic[ChatType.BANGPAI] = this.contentPane4;
         this.contentPane_dic[ChatType.PUBLIC_CHAT] = this.contentPane5;
         this.setDefaultTabBtn(this.tabBtn0);
         addEventListener(Event.ADDED_TO_STAGE,this.__onAdded);
         ChatEvent.dispatcher.addEventListener(ChatEvent.UI_SELECT_CHANNEL,this.__onSelectChannelHandler,false,0,true);
         ChatEvent.dispatcher.addEventListener(ChatEvent.UI_INSERT_FACE,this.__onFaceClickHandler,false,0,true);
         this.chatBg.alpha = 1.2;
         this.chatBg.addEventListener(MouseEvent.MOUSE_OVER,this.onMouseOver);
         this.chatBg.addEventListener(MouseEvent.MOUSE_OUT,this.onMouseOut);
         this.chatBg.addEventListener(MouseEvent.MOUSE_DOWN,this.onMouseClickChatPane);
         EventManager.addEventListener(ChatEvent.CHECK_ONLINE,this.onChatCheckOnline);
         this.channels_dic = ChatType.getDictionary();
         this.position_dic = ChatType.getDictionaryPosition();
         var _loc5_:Object = ImgUtil.getImg(ImgType.Etc,"laba");
         this.speakerItemId = int(_loc5_.itemid);
         API.resetFocus(this);
         API.resetFocus();
         this._realityHeight = this.chatBg.height;
         addEventListener(TextEvent.LINK,this.clickLinkHandler);
      }
      
      private function isExitesSameNameItem(param1:Object) : int
      {
         var _loc3_:Object = null;
         var _loc2_:int = 0;
         for each(_loc3_ in this.showItems)
         {
            if(_loc3_.name.indexOf(param1.name) != -1)
            {
               _loc2_++;
            }
         }
         return _loc2_;
      }
      
      private function onOutHand(param1:FocusEvent) : void
      {
         IME.enabled = false;
      }
      
      private function __overTextHandler(param1:ChatEvent) : void
      {
         this.curBox = null;
         var _loc2_:MTextSprite = MTextSprite(param1.target);
         this.curBox = _loc2_;
         this.curBox.addEventListener(MouseEvent.MOUSE_MOVE,this.mouse_move);
      }
      
      public function onArrowBtnClick(param1:MouseEvent = null) : void
      {
         this.arrowBtn.enabled = false;
         if(this.arrowBtn.selected)
         {
            this.chatBg.height -= RESIZE_HEIGHT;
            this.chatBg.y += RESIZE_HEIGHT;
            if(this.chatBg.height < RESIZE_HEIGHT)
            {
               this.speakerPane.y += RESIZE_HEIGHT;
            }
            this.chatScrollPane.height -= RESIZE_HEIGHT;
            this.arrowBtn.selected = false;
            this.arrowBtnToolTip.text = CN.COMMON_EXPAND + this.arrowBtnShortcutKey;
         }
         else
         {
            this.chatBg.height += RESIZE_HEIGHT;
            this.chatBg.y -= RESIZE_HEIGHT;
            if(this.chatBg.height > RESIZE_HEIGHT)
            {
               this.speakerPane.y -= RESIZE_HEIGHT;
            }
            this.chatScrollPane.height += RESIZE_HEIGHT;
            this.arrowBtn.selected = true;
            this.arrowBtnToolTip.text = CN.COMMON_COLLAPSED + this.arrowBtnShortcutKey;
         }
         this.arrowBtn.enabled = true;
         this.updateChatScrollPane();
         this.setRealityHeight();
      }
      
      private function getNextY(param1:Sprite) : int
      {
         var _loc4_:DisplayObject = null;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc2_:int = param1.numChildren;
         var _loc3_:int = 0;
         if(this.isMaxVerticalPosition())
         {
            while(param1.numChildren > ChatUtil.DEFAULT_SHOW_CHAT_COUNT)
            {
               _loc4_ = param1.getChildAt(0);
               _loc5_ = _loc4_.height;
               param1.removeChildAt(0);
               _loc2_ = param1.numChildren;
               _loc6_ = 0;
               while(_loc6_ < _loc2_)
               {
                  param1.getChildAt(_loc6_).y = param1.getChildAt(_loc6_).y - _loc5_;
                  _loc6_++;
               }
            }
         }
         if(_loc2_ > 0)
         {
            _loc6_ = 0;
            while(_loc6_ < _loc2_)
            {
               _loc3_ += param1.getChildAt(_loc6_).height;
               _loc6_++;
            }
         }
         return _loc3_;
      }
      
      private function replaceURL(param1:String) : String
      {
         var _loc2_:String = null;
         var _loc3_:String = "<herf_begin>";
         var _loc4_:RegExp = /<herf_begin>/gim;
         var _loc5_:RegExp = /<herf_end,.*?>/gim;
         var _loc6_:int = param1.search(_loc4_);
         var _loc7_:int = param1.search(_loc5_);
         if(_loc6_ == -1 || _loc7_ == -1)
         {
            return param1;
         }
         return "<font color=\"#00ff00\"><a href=\"event:" + ChatUtil.URL + "|" + this.getURL(param1.substring(_loc7_)) + "\"><u>【" + param1.substring(_loc6_ + _loc3_.length,_loc7_) + "】</u></a></font>";
      }
      
      public function removeKeyDownEvent() : void
      {
         if(stage)
         {
            stage.removeEventListener(KeyboardEvent.KEY_DOWN,this.__onKeyDown);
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
      
      private function onMouseClickChatPane(param1:MouseEvent) : void
      {
         if(!(param1.target is BaseButton) && !(param1.target is LabelButton))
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
      }
      
      private function getYizhiId(param1:String) : String
      {
         var _loc2_:String = param1;
         var _loc3_:RegExp = /<yizhi>.*?<\/yizhi>/gim;
         var _loc4_:Array = _loc2_.match(_loc3_);
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_.length)
         {
            this.regExpStr = _loc4_[_loc5_];
            _loc2_ = _loc2_.replace(_loc4_[_loc5_],this.getYizhiName());
            _loc5_++;
         }
         return _loc2_;
      }
      
      private function getURL(param1:String) : String
      {
         var _loc2_:String = null;
         var _loc3_:String = "{";
         var _loc4_:String = "}";
         var _loc5_:int = param1.search(_loc3_);
         var _loc6_:int = param1.search(_loc4_);
         if(_loc5_ == -1 || _loc6_ == -1)
         {
            return "";
         }
         return param1.substring(_loc5_ + _loc3_.length,_loc6_);
      }
      
      public function setShortcutKeyText(param1:Dictionary) : void
      {
         var _loc2_:Object = null;
         var _loc3_:String = null;
         for(_loc2_ in param1)
         {
            if(!(_loc2_ != 0 && Boolean(param1[_loc2_])))
            {
               continue;
            }
            switch(param1[_loc2_].action)
            {
               case KeyDef.KEY_ID_16:
                  _loc3_ = this.arrowBtn.selected ? CN.COMMON_EXPAND : CN.COMMON_COLLAPSED;
                  this.arrowBtnShortcutKey = "(" + CN.SYSTEM_CONFIG_SHORTCUT_KEY_SET_BTN + "：" + KeyUtil.getKeyboardCellValue(int(_loc2_)).name + ")";
                  this.arrowBtnToolTip.text = _loc3_ + this.arrowBtnShortcutKey;
            }
         }
      }
      
      private function addMenuNameArrItem(param1:Array, param2:String) : Array
      {
         var _loc3_:Array = param1;
         _loc3_.push(param2);
         return _loc3_;
      }
      
      private function setRealityHeight() : void
      {
         if(this.speakerPane.visible)
         {
            this._realityHeight = this.chatBg.height + this.speakerPane.height;
         }
         else
         {
            this._realityHeight = this.chatBg.height;
         }
         var _loc1_:ChatEvent = new ChatEvent(ChatEvent.ONARROW_BTN);
         _loc1_.realityHeight = this._realityHeight;
         dispatchEvent(_loc1_);
      }
      
      private function getYizhiName() : String
      {
         var _loc1_:int = 0;
         var _loc2_:String = null;
         var _loc3_:String = "<yizhi>";
         var _loc4_:String = "</yizhi>";
         var _loc5_:int = this.regExpStr.search(_loc3_);
         var _loc6_:int = this.regExpStr.search(_loc4_);
         if(_loc5_ == -1 || _loc6_ == -1)
         {
            return this.regExpStr;
         }
         _loc1_ = int(this.regExpStr.substring(_loc5_ + _loc3_.length,_loc6_));
         _loc2_ = YiZhiManager.getInstance().getYiZhiNameById(_loc1_);
         var _loc7_:TextField = new TextField();
         _loc7_.htmlText = _loc2_;
         this._tag.push({
            "name":_loc7_.text,
            "id":_loc1_
         });
         return _loc2_;
      }
      
      public function addChatText(param1:String, param2:String, param3:Boolean, param4:* = null) : void
      {
      }
      
      public function addWhisperText(param1:String, param2:uint, param3:String, param4:String, param5:Boolean, param6:* = null) : void
      {
         this.setMsg(param1,param2,param3,param4,param5,param6);
      }
      
      private function updateChatScrollPane() : void
      {
         if(this.chatScrollPane.verticalScrollPosition != this.chatScrollPane.maxVerticalScrollPosition)
         {
            this.chatScrollPane.update();
         }
         else
         {
            this.chatScrollPane.update();
            this.chatScrollPane.verticalScrollPosition = this.chatScrollPane.maxVerticalScrollPosition;
         }
      }
      
      private function __onAdded(param1:Event) : void
      {
         stage.addEventListener(KeyboardEvent.KEY_DOWN,this.__onKeyDown);
      }
      
      private function setDataType(param1:String) : String
      {
         var _loc2_:int = 0;
         while(_loc2_ < this.chatRecord.length)
         {
            if(this.chatRecord[_loc2_].content == param1)
            {
               return this.chatRecord[_loc2_].type;
            }
            _loc2_++;
         }
         return null;
      }
      
      public function changePublicChannel() : void
      {
         this.changeChannel(ChatType.getChannelName(ChatType.PUBLIC_CHAT));
      }
      
      private function selectGroupChannel(param1:String) : void
      {
         if(param1 != null)
         {
            this.selectedGroupName = param1;
            this.changeChannel(ChatType.getChannelName(ChatType.GROUP));
         }
      }
      
      private function __clickTextHandler(param1:ChatEvent) : void
      {
         var _loc2_:Array = null;
         var _loc3_:Object = null;
         this._tempLinkDown = true;
         _loc2_ = param1.eventText.split("|");
         this._playId = MTextSprite(param1.target).data.playId;
         this._playLevel = MTextSprite(param1.target).data.level;
         if(_loc2_.length > 1)
         {
            switch(_loc2_[0])
            {
               case ChatUtil.EVENT_PLAYER:
                  this.removePopupMenu();
                  this.removeChannelMenu();
                  if(API.dataCenter.stats.level < ShituList.LIMIT_LEVEL && this._playLevel >= ShituList.LIMIT_LEVEL && !Config.SHITU_OFF)
                  {
                     this.menuNameArr = [CN.POPUP_FRIEND,CN.POPUP_BLACK2,CN.POPUP_PRIVATE,CN.POPUP_TEAM,CN.POPUP_QUERY,CN.USER_INFO_BTN_TRADE_INVITE,CN.POPUP_JIAZU,CN.SELECT_TANWEI,CN.SEND_QIUHUN,LangUtil.get("BAISHI_TEXT")];
                  }
                  else if(API.dataCenter.stats.level >= ShituList.LIMIT_LEVEL && this._playLevel < ShituList.LIMIT_LEVEL && !Config.SHITU_OFF)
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
                  this._playName = this.curPopupMenuCharName;
                  if(PopUpMananger.stage)
                  {
                     PopUpMananger.stage.addChild(this.popupMenu);
                  }
                  break;
               case ChatUtil.EVENT_ITEM:
                  _loc3_ = this.searchShowItem(_loc2_[1],_loc2_[2],_loc2_[3]);
                  if(_loc3_)
                  {
                     API.ui.content.setItemInfoWindowData(_loc3_);
                  }
                  break;
               case ChatUtil.URL:
                  if(_loc2_[1] == "junqing")
                  {
                     HuSongQuestManager.getInstance().gotoStartQuestNpcPoint();
                  }
                  else
                  {
                     API.ui.content.showFirstCZWindow();
                  }
            }
         }
      }
      
      private function createMsgBox(param1:String, param2:*) : MTextSprite
      {
         var _loc3_:MTextSprite = new MTextSprite();
         _loc3_.width = MTextSprite.TEXT_WIDTH;
         _loc3_.text = param1;
         _loc3_.tag = param2;
         _loc3_.type = this._channelType;
         _loc3_.addEventListener(ChatEvent.CHECK_ONLINE,this.__clickTextHandler);
         _loc3_.addEventListener(ChatEvent.CHECK_OVER,this.__overTextHandler);
         _loc3_.addEventListener(ChatEvent.CHECK_OUT,this.__outTextHandler);
         _loc3_.drawNow();
         return _loc3_;
      }
      
      public function addKeyDownEvent() : void
      {
         if(stage)
         {
            stage.addEventListener(KeyboardEvent.KEY_DOWN,this.__onKeyDown);
         }
      }
      
      private function filtrateSystemInfo(param1:Object) : Object
      {
         if(param1.timer != null)
         {
            if(getTimer() - param1.timer < 30000)
            {
               return param1;
            }
            return null;
         }
         return param1;
      }
      
      private function __textInputChange(param1:Event) : void
      {
         var _loc2_:* = 0;
         while(_loc2_ < this.showItems.length)
         {
            if(this.inputTextField.text.indexOf(this.showItems[_loc2_].name) == -1)
            {
               this.showItems.splice(_loc2_,1);
               _loc2_--;
            }
            _loc2_++;
         }
      }
      
      private function addMsgToContentPane(param1:Object) : void
      {
         var _loc3_:Sprite = null;
         var _loc2_:MTextSprite = this.createMsgBox(param1.content,this._tag);
         _loc2_.data = param1;
         switch(param1.position)
         {
            case MessagePosition.MISC:
               _loc3_ = this.contentPane;
               break;
            case MessagePosition.GENERAL:
               _loc3_ = this.contentPane1;
               break;
            case MessagePosition.WHISPER:
               _loc3_ = this.contentPane2;
               break;
            case MessagePosition.PARTY:
               _loc3_ = this.contentPane3;
               break;
            case MessagePosition.GUILD:
               _loc3_ = this.contentPane4;
               break;
            case MessagePosition.WORLD:
               _loc3_ = this.contentPane5;
         }
         _loc2_.y = this.getNextY(_loc3_);
         _loc3_.addChild(_loc2_);
         this.updateChatScrollPane();
      }
      
      private function setTip(param1:String, param2:int, param3:String = null) : void
      {
         var _loc5_:String = null;
         var _loc6_:Object = null;
         if(Boolean(_loc5_) && Boolean(Config.forbiddenStr) && ChatUtil.replaceForbiddenName(_loc5_))
         {
            return;
         }
         if(param2 == MessagePosition.LABA)
         {
            return;
         }
         this._channelType = param3;
         var _loc4_:String = "<font color=\"#b0e0e6\">" + "『" + ChatType.getChannelName(param3) + "』" + "</font>";
         this._tag = [];
         if(ChatType.NOTICE == param3)
         {
            _loc5_ = "<font color=\"#ffffff\">" + this.getYizhiId(param1) + "</font>";
            _loc5_ = "<font color=\"#ffffff\">" + this.matchURL(_loc5_) + "</font>";
         }
         else
         {
            _loc5_ = "<font color=\"#ffffff\">" + param1 + "</font>";
         }
         if(param3 != null)
         {
            ++this.msgId;
            _loc6_ = {
               "recordId":this.msgId,
               "position":param2,
               "type":param3,
               "content":_loc4_ + _loc5_,
               "timer":getTimer()
            };
            switch(param2)
            {
               case MessagePosition.MISC:
                  this.chatRecord1.push(_loc6_);
                  break;
               case MessagePosition.GENERAL:
                  this.chatRecord2.push(_loc6_);
                  break;
               case MessagePosition.WHISPER:
                  this.chatRecord3.push(_loc6_);
                  break;
               case MessagePosition.PARTY:
                  this.chatRecord4.push(_loc6_);
                  break;
               case MessagePosition.GUILD:
                  this.chatRecord5.push(_loc6_);
                  break;
               case MessagePosition.WORLD:
                  this.chatRecord6.push(_loc6_);
            }
            this.putMsgIntoTroop(_loc6_);
         }
      }
      
      private function __onKeyDown(param1:KeyboardEvent) : void
      {
         if(API.stage.focus == this.inputTextField)
         {
            if(param1.keyCode == KeyCode.KEY_ESC)
            {
               API.resetFocus();
            }
            if((param1.keyCode == KeyCode.KEY_UP || param1.keyCode == KeyCode.KEY_DOWN) && this.myChatLog.length > 0)
            {
               this.showLog(param1.keyCode);
            }
            if(this.inputTextField.text == "")
            {
               if(param1.keyCode == KeyCode.KEY_ENTER || param1.keyCode == KeyCode.KEY_LEFT || param1.keyCode == KeyCode.KEY_RIGHT)
               {
                  API.resetFocus();
               }
            }
            else if(param1.keyCode == KeyCode.KEY_ENTER)
            {
               this.__sendMsg();
            }
         }
         else
         {
            switch(param1.keyCode)
            {
               case KeyCode.KEY_ENTER:
                  if(Boolean(API.ui.content.cashShopWindow) && API.stage.focus == API.ui.content.cashShopWindow.keywordsText)
                  {
                     API.ui.content.cashShopWindow.__search();
                  }
                  else
                  {
                     API.resetFocus(this.inputTextField);
                  }
                  break;
               case KeyCode.KEY_ESC:
                  API.ui.content.escCloseWindow();
            }
         }
      }
      
      private function onChannelBtnClick(param1:MouseEvent) : void
      {
         if(Boolean(this.channelMenu) && this.contains(this.channelMenu))
         {
            this.removeChannelMenu();
         }
         else
         {
            this.channelMenu = new MPopupMenu(ChatType.CHANNEL_LISTS,this.channelBtn.width + 16,new MPopupMenu_background2());
            this.channelMenu.x = this.channelBtn.x - 8;
            this.channelMenu.y = this.channelBtn.y - this.channelMenu.height + 5;
            this.channelMenu.addEventListener(MPopupMenuEvent.UI_MENU_ITEM_CLICK,this.onChannelMenuClick);
            this.channelMenu.setToolTip(CN.CHATPANE_BTN_TIP_TEXT);
            this.addChild(this.channelMenu);
            param1.stopImmediatePropagation();
         }
      }
      
      private function setDefaultTabBtn(param1:MButton3) : void
      {
         if(this.selectedTabBtn != null)
         {
            this.selectedTabBtn.enabled = true;
         }
         this.selectedTabBtn = param1;
         this.selectedTabBtn.enabled = false;
         if(ChatType.getChannelName(ChatType.ZONGHE) != this.selectedTabBtn.text)
         {
            this.selectedChannelType = ChatType.getChannelType(this.selectedTabBtn.text);
            this.selectedChannelName = this.selectedTabBtn.text;
            this.channelBtn.text = this.selectedChannelName;
         }
         if(this.shanArr[this.selectedChannelType])
         {
            this.removeChild(this.shanArr[this.selectedChannelType]);
            delete this.shanArr[this.selectedChannelType];
            this.shanArr[this.selectedChannelType] = null;
         }
         var _loc2_:String = ChatType.getChannelType(this.selectedTabBtn.text);
         switch(_loc2_)
         {
            case ChatType.ZONGHE:
               this.chatScrollPane.source = this.contentPane;
               break;
            case ChatType.PUTONG:
               this.chatScrollPane.source = this.contentPane1;
               break;
            case ChatType.WHISPER:
               this.chatScrollPane.source = this.contentPane2;
               break;
            case ChatType.DUIWU:
               this.chatScrollPane.source = this.contentPane3;
               break;
            case ChatType.BANGPAI:
               this.chatScrollPane.source = this.contentPane4;
               break;
            case ChatType.PUBLIC_CHAT:
               this.chatScrollPane.source = this.contentPane5;
         }
         this.updateChatScrollPaneTab();
      }
      
      public function setWhisperInput(param1:String) : void
      {
         this.selectedChannelName = ChatType.getChannelName(ChatType.WHISPER);
         this.selectedChannelType = ChatType.WHISPER;
         this.channelBtn.text = this.selectedChannelName;
         this.whisperCharName = param1;
         this.selectedGroupName = "";
      }
      
      private function isMaxVerticalPosition() : Boolean
      {
         return this.chatScrollPane.verticalScrollPosition == this.chatScrollPane.maxVerticalScrollPosition;
      }
      
      public function addTroopChatText(param1:String, param2:String, param3:Boolean, param4:* = null) : void
      {
      }
      
      private function __sendMsg(param1:MouseEvent = null) : void
      {
         var _loc3_:int = 0;
         var _loc4_:String = null;
         var _loc5_:int = 0;
         var _loc6_:ChatEvent = null;
         var _loc2_:String = this.inputTextField.text;
         if(_loc2_.length == 0)
         {
            return;
         }
         if(Config.forbiddenStr && ChatUtil.replaceForbiddenName(_loc2_))
         {
            this.inputTextField.text = "";
            return;
         }
         if(this.selectedChannelType != ChatType.WHISPER)
         {
            _loc2_ = ChatUtil.filterStr(this.inputTextField.text,this.showItems);
         }
         if(this.selectedChannelType == ChatType.WHISPER)
         {
            if(_loc2_.charAt(0) != "/")
            {
               return;
            }
            _loc3_ = _loc2_.search(" ");
            if(_loc3_ == -1)
            {
               return;
            }
         }
         if(_loc2_.charAt(0) == "/")
         {
            _loc3_ = _loc2_.search(" ");
            if(_loc3_ == -1)
            {
               return;
            }
            this.selectedChannelType = ChatType.WHISPER;
            this.whisperCharName = _loc2_.substr(1,_loc3_ - 1);
            _loc2_ = _loc2_.substr(_loc3_ + 1);
            _loc2_ = ChatUtil.filterStr(_loc2_,this.showItems);
            this.inputTextField.text = "/" + this.whisperCharName + " ";
         }
         else
         {
            this.inputTextField.text = "";
         }
         if(this.selectedChannelType == ChatType.SPEAKER && API.dataCenter.isBagExistItem(this.speakerItemId) == 0)
         {
            _loc4_ = ChatType.getChannelType(this.selectedTabBtn.text);
            this.setTip(CN.LABA_COUNT,this.position_dic[_loc4_],_loc4_);
            return;
         }
         if(this.selectedChannelType == ChatType.PUBLIC_CHAT)
         {
            _loc5_ = getTimer();
            if(this.lastSendTime == -1)
            {
               this.lastSendTime = _loc5_;
            }
            else
            {
               if(_loc5_ - this.lastSendTime < WORLD_CHANNEL_TIME_CD)
               {
                  this.setTip(CN.PUBLIC_CHAT_CD,MessagePosition.WORLD,ChatType.PUBLIC_CHAT);
                  this.showItems = [];
                  return;
               }
               this.lastSendTime = _loc5_;
            }
         }
         if(!this.checkTime())
         {
            this.setTip(CN.CHAT_TIP_SEND_TOO_FAST,this.position_dic[this.selectedChannelType],this.selectedChannelType);
            this.showItems = [];
            return;
         }
         if(_loc2_.search(/\s*\S+/) != -1)
         {
            this.myChatLog.push(_loc2_);
            this.curLogIndex = this.myChatLog.length;
            this.showItmeLog.push(this.showItems);
            _loc6_ = new ChatEvent(ChatEvent.CHAT_TEXT);
            _loc6_.chatType = this.selectedChannelType;
            _loc6_.chatText = _loc2_;
            _loc6_.playName = this.whisperCharName;
            if(this.selectedChannelType != ChatType.WHISPER)
            {
               if(this.selectedChannelType == ChatType.GROUP)
               {
                  _loc6_.groupName = this.selectedGroupName;
               }
            }
            if(this.showItems.length > 0)
            {
               _loc6_.tag = this.showItems;
            }
            dispatchEvent(_loc6_);
            this.showItems = [];
         }
      }
      
      public function changeUnionChannel() : void
      {
         this.changeChannel(ChatType.getChannelName(ChatType.BANGPAI));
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
      
      private function showLog(param1:int) : void
      {
         this.showItems = [];
         if(this.myChatLog.length > 0)
         {
            if(param1 == KeyCode.KEY_UP)
            {
               --this.curLogIndex;
               if(this.curLogIndex < 0)
               {
                  this.curLogIndex = this.myChatLog.length - 1;
               }
            }
            else if(param1 == KeyCode.KEY_DOWN)
            {
               ++this.curLogIndex;
               if(this.curLogIndex >= this.myChatLog.length)
               {
                  this.curLogIndex = 0;
               }
            }
            this.showItems = this.showItmeLog[this.curLogIndex];
            this.inputTextField.text = this.myChatLog[this.curLogIndex];
            this.inputTextField.setSelection(this.inputTextField.text.length,this.inputTextField.text.length);
         }
      }
      
      private function __outTextHandler(param1:ChatEvent) : void
      {
         API.ui.content.removeItemInfoWindow(null);
         this.itmeName = null;
      }
      
      public function addMsg(param1:String, param2:uint, param3:String, param4:String, param5:Boolean, param6:String = null, param7:* = null, param8:int = 0, param9:int = 0, param10:int = -1) : void
      {
         if(ChatType.SYSTEM == param1 || ChatType.NOTICE == param1)
         {
            this.addSysMsg(param3,param2,param1);
         }
         else
         {
            this.setMsg(param1,param2,param3,param4,param5,param6,param7,param8,param9,param10);
         }
      }
      
      private function onChatCheckOnline(param1:ChatEvent) : void
      {
         API.stage.focus = this.inputTextField;
         this.inputTextField.text = "/" + param1.playName + " ";
         this.changeChannel(ChatType.getChannelName(ChatType.WHISPER));
         this.inputTextField.setSelection(this.inputTextField.text.length + 1,this.inputTextField.text.length + 1);
      }
      
      override public function get height() : Number
      {
         return 118;
      }
      
      public function addGroupChatText(param1:String, param2:String, param3:Boolean, param4:* = null) : void
      {
      }
      
      private function onCharMenuClick(param1:MPopupMenuEvent) : void
      {
         var _loc2_:ChatEvent = null;
         var _loc3_:TroopWindowEvent = null;
         var _loc4_:TradeWindowEvent = null;
         switch(param1.itemText)
         {
            case CN.POPUP_FRIEND:
               this.__confirmAddFriend(this.curPopupMenuCharName,this._playId);
               break;
            case CN.POPUP_BLACK2:
               FriendChatManage.getInstance().addMemberToBlackList(this._playId);
               break;
            case CN.POPUP_PRIVATE:
               _loc2_ = new ChatEvent(ChatEvent.CHECK_ONLINE);
               _loc2_.playName = this.curPopupMenuCharName;
               EventManager.dispatchEvent(_loc2_);
               break;
            case CN.POPUP_TEAM:
               _loc3_ = new TroopWindowEvent(TroopWindowEvent.INVITE);
               _loc3_.charName = this.curPopupMenuCharName;
               EventManager.dispatchEvent(_loc3_);
               break;
            case CN.POPUP_QUERY:
               API.ui.clickCharacter(this._playId);
               break;
            case CN.USER_INFO_BTN_TRADE_INVITE:
               _loc4_ = new TradeWindowEvent(TradeWindowEvent.TRADE_INVITE);
               _loc4_.charId = this._playId;
               EventManager.dispatchEvent(_loc4_);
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
            case CN.ZENGHUA:
               MarryTableManager.getInstance().openMarryZengHuaWindow(this._playId,this._playName,this._playFace,this._playLevel);
         }
         this.curPopupMenuCharName = "";
         this.removePopupMenu();
      }
      
      private function changeChannel(param1:String) : void
      {
         if(this.isChangeChannel)
         {
            this.selectedChannelName = param1;
            this.removeChannelMenu();
            if(this.selectedChannelType != ChatType.GROUP)
            {
               this.selectedGroupName = "";
            }
            this.setChannelTab();
         }
         else
         {
            this.selectedChannelType = ChatType.getChannelType(param1);
            this.selectedChannelName = param1;
            this.channelBtn.text = this.selectedChannelName;
         }
      }
      
      public function changeTroopChannel() : void
      {
         this.changeChannel(ChatType.getChannelName(ChatType.DUIWU));
      }
      
      private function verdictLevel(param1:int) : Boolean
      {
         if(API.dataCenter.stats.level >= param1)
         {
            return true;
         }
         return false;
      }
      
      private function selectWhisperChannel(param1:String) : void
      {
         if(param1 != null && param1 != "")
         {
            this.whisperCharName = param1;
            if(this.selectedWhisperRecord.indexOf(this.whisperCharName) == -1)
            {
               this.selectedWhisperRecord.push(this.whisperCharName);
            }
            this.changeChannel(ChatType.getChannelName(ChatType.WHISPER));
         }
      }
      
      private function updateChatScrollPaneTab() : void
      {
         this.chatScrollPane.update();
         if(Boolean(this.chatScrollPane) && Boolean(this.chatScrollPane.stage))
         {
            this.chatScrollPane.verticalScrollPosition = this.chatScrollPane.maxVerticalScrollPosition;
         }
      }
      
      public function addOfflineWarning(param1:String) : void
      {
         var _loc2_:int = this.selectedWhisperRecord.indexOf(param1);
         if(_loc2_ != -1)
         {
            this.selectedWhisperRecord.splice(_loc2_,1);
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
               if(this.curBox.type == ChatType.NOTICE)
               {
                  API.ui.content.setItemInfoWindowData(_loc15_.id,1);
               }
               else
               {
                  API.ui.content.setItemInfoWindowData(_loc15_);
               }
            }
         }
      }
      
      private function clickLinkHandler(param1:TextEvent) : void
      {
         var _loc3_:String = null;
         var _loc2_:int = param1.text.indexOf("[wasai]");
         if(_loc2_ != -1)
         {
            _loc3_ = param1.text.substr(_loc2_ + 7);
            Util.goURL(_loc3_);
         }
      }
      
      private function __onSelectChannelHandler(param1:ChatEvent) : void
      {
         if(param1.chatType == ChatType.GROUP)
         {
            this.selectedGroupName = param1.groupName;
         }
         this.changeChannel(ChatType.getChannelName(param1.chatType));
      }
      
      public function setSpeakPaneY() : void
      {
         this.speakerPane.y = this.chatBg.y - this.speakerPane.height - 1;
         this.setRealityHeight();
      }
      
      public function removeItemInfoWindow() : void
      {
         if(this.itemInfoWindow)
         {
            this.itemInfoWindow.onCloseBtnClick(null);
            this.itemInfoWindow = null;
         }
      }
      
      public function addNNeapChatText(param1:String, param2:String, param3:Boolean, param4:* = null) : void
      {
      }
      
      public function addSendWhisperFailWarning(param1:String) : void
      {
      }
      
      private function matchURL(param1:String) : String
      {
         var _loc2_:String = param1;
         var _loc3_:RegExp = /<herf_begin>.*?<herf_end,.*?>/gim;
         var _loc4_:Array = _loc2_.match(_loc3_);
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc2_ = _loc2_.replace(_loc4_[_loc5_],this.replaceURL(_loc4_[_loc5_]));
            _loc5_++;
         }
         return _loc2_;
      }
      
      private function onMouseOut(param1:Event) : void
      {
         API.world.stopGlobalMouseCapture();
      }
      
      public function addUnionChatText(param1:String, param2:String, param3:Boolean, param4:* = null) : void
      {
      }
      
      public function addSysMsg(param1:String, param2:uint, param3:String = "system") : void
      {
         this.setTip(param1,param2,param3);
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
      
      private function checkTimeIterance() : Boolean
      {
         var _loc1_:Date = new Date();
         var _loc2_:Number = _loc1_.getTime() - this.lastMsgTimeIterance.getTime();
         this.lastMsgTimeIterance = _loc1_;
         if(_loc2_ > 120000)
         {
            return true;
         }
         return false;
      }
      
      private function getTabBtn(param1:String = "publicChat") : MButton3
      {
         switch(param1)
         {
            case ChatType.PUTONG:
               return this.tabBtn1;
            case ChatType.WHISPER:
               return this.tabBtn2;
            case ChatType.DUIWU:
               return this.tabBtn3;
            case ChatType.BANGPAI:
               return this.tabBtn4;
            case ChatType.PUBLIC_CHAT:
               return this.tabBtn5;
            default:
               return this.tabBtn0;
         }
      }
      
      public function insertShowItem(param1:Object) : void
      {
         var _loc3_:int = 0;
         var _loc4_:String = null;
         var _loc2_:Object = Util.deepCloneObject(param1);
         if(this.showItems.length > 2)
         {
            this.setTip(CN.ITEM_INFO_WINDOW_MAX_THREE,this.position_dic[this.selectedChannelType],ChatType.SYSTEM);
         }
         else if(this.checkExitsShowItem(_loc2_))
         {
            this.setTip(CN.ITEM_INFO_WINDOW_INSERTED,this.position_dic[this.selectedChannelType],ChatType.SYSTEM);
         }
         else
         {
            _loc3_ = this.isExitesSameNameItem(_loc2_);
            _loc4_ = "";
            if(_loc3_ > 0)
            {
               _loc4_ = "【" + _loc2_.name + "(" + _loc3_ + ")】";
            }
            else
            {
               _loc4_ = "【" + _loc2_.name + "】";
            }
            if(this.inputTextField.text.length + _loc4_.length <= ChatUtil.INPUT_MAX_CHARS)
            {
               _loc2_.name = _loc4_;
               this.showItems.push(_loc2_);
               ChatUtil.insertString(_loc4_,this.inputTextField);
            }
         }
      }
      
      private function setChannelTab() : void
      {
         var _loc1_:int = 0;
         while(_loc1_ < this.tabBtns.length)
         {
            if(this.tabBtns[_loc1_].text == this.selectedChannelName)
            {
               this.setDefaultTabBtn(this.tabBtns[_loc1_]);
            }
            _loc1_++;
         }
      }
      
      private function onFaceBtnClick(param1:MouseEvent) : void
      {
         var _loc2_:MenuEvent = new MenuEvent(MenuEvent.UI_SET_WINDOW_VISIBLE);
         _loc2_.windowName = UIConfig.FACE_WINDOW;
         dispatchEvent(_loc2_);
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
      
      private function onChannelMenuClick(param1:MPopupMenuEvent) : void
      {
         API.stage.focus = this.inputTextField;
         switch(param1.itemText)
         {
            case ChatType.getChannelName(ChatType.PUTONG):
               this.changeChannel(ChatType.CHANNELS[1]);
               this.inputTextField.text = "";
               break;
            case ChatType.getChannelName(ChatType.WHISPER):
               this.changeChannel(ChatType.getChannelName(ChatType.WHISPER));
               this.inputTextField.text = "/";
               break;
            case ChatType.getChannelName(ChatType.DUIWU):
               this.changeTroopChannel();
               this.inputTextField.text = "";
               break;
            case ChatType.getChannelName(ChatType.BANGPAI):
               this.changeUnionChannel();
               this.inputTextField.text = "";
               break;
            case ChatType.getChannelName(ChatType.SPEAKER):
               this.inputTextField.text = "";
               this.changeChannel(ChatType.CHANNELS[6]);
               this.channelBtn.text = this.selectedChannelName = ChatType.CHANNELS[6];
               this.selectedChannelType = ChatType.getChannelType(ChatType.CHANNELS[6]);
               break;
            case ChatType.getChannelName(ChatType.PUBLIC_CHAT):
               this.inputTextField.text = "";
               this.changeChannel(ChatType.CHANNELS[5]);
               this.channelBtn.text = this.selectedChannelName = ChatType.CHANNELS[5];
               this.selectedChannelType = ChatType.getChannelType(ChatType.CHANNELS[5]);
         }
         this.inputTextField.setSelection(this.inputTextField.text.length + 1,this.inputTextField.text.length + 1);
         this.removeChannelMenu();
         this.showItems = [];
      }
      
      private function getURLTip(param1:String) : String
      {
         var _loc2_:Array = param1.split(",");
         return _loc2_[1];
      }
      
      public function autoSendMsgWorld(param1:String, param2:String = "publicChat") : void
      {
         var _loc4_:int = 0;
         if(param1 == null || param1 == "")
         {
            return;
         }
         if(param1.length > ChatUtil.INPUT_MAX_CHARS)
         {
            return;
         }
         this.setDefaultTabBtn(this.getTabBtn(param2));
         this.changeChannel(ChatType.getChannelName(param2));
         if(this.selectedChannelType == ChatType.PUBLIC_CHAT)
         {
            _loc4_ = getTimer();
            if(this.lastSendTime == -1)
            {
               this.lastSendTime = _loc4_;
            }
            else
            {
               if(_loc4_ - this.lastSendTime < WORLD_CHANNEL_TIME_CD)
               {
                  this.setTip(CN.PUBLIC_CHAT_CD,MessagePosition.WORLD,ChatType.PUBLIC_CHAT);
                  this.showItems = [];
                  return;
               }
               this.lastSendTime = _loc4_;
            }
         }
         param1 = ChatUtil.filterStr(param1);
         if(Config.forbiddenStr && ChatUtil.replaceForbiddenName(param1))
         {
            return;
         }
         var _loc3_:ChatEvent = new ChatEvent(ChatEvent.CHAT_TEXT);
         _loc3_.chatType = this.selectedChannelType;
         _loc3_.chatText = param1;
         _loc3_.playName = "";
         dispatchEvent(_loc3_);
      }
      
      private function __onFaceClickHandler(param1:ChatEvent) : void
      {
         var _loc2_:Array = null;
         var _loc3_:int = 0;
         var _loc4_:String = null;
         var _loc5_:int = 0;
         if(this.inputTextField.text.length <= ChatUtil.INPUT_MAX_CHARS)
         {
            _loc2_ = this.inputTextField.text.match(this.facePattern);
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
               ChatUtil.insertString("[" + param1.faceId + "]",this.inputTextField);
            }
         }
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
            API.ui.addNotice(CN.FRIEND_TIP_INPUT_CHAR_NAME);
         }
         else if(API.dataCenter.friendListData.isFriend(param2))
         {
            API.ui.addNotice(CN.FRIEND_TIP_CHAR_IS_FRIEND_ALREADY);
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
      
      private function addMoreMsgToContentPane(param1:Array) : void
      {
         var _loc2_:Object = null;
         for each(_loc2_ in param1)
         {
            this.addMsgToContentPane(_loc2_);
         }
      }
      
      private function checkExitsShowItem(param1:Object) : Boolean
      {
         var _loc2_:Object = null;
         for each(_loc2_ in this.showItems)
         {
            if(_loc2_.category == param1.category && _loc2_.id == param1.id && _loc2_.position == param1.position)
            {
               return true;
            }
         }
         return false;
      }
      
      private function setMsg(param1:String, param2:int, param3:String, param4:String, param5:Boolean, param6:String = null, param7:* = null, param8:int = 0, param9:int = 0, param10:int = -1) : void
      {
         var _loc14_:ShandongBtnF = null;
         if(Boolean(param3) && Boolean(Config.forbiddenStr) && ChatUtil.replaceForbiddenName(param3))
         {
            return;
         }
         if(param1 == ChatType.SPEAKER)
         {
            this.speakerPane.setMsg(param1,param3,param4,param5,param6,param7,param8,param10);
            this.speakerPane.visible = true;
            this.setSpeakPaneY();
            return;
         }
         this._channelType = param1;
         this._tag = param7;
         if(API.dataCenter.friendListData.isCharacterINBlackList(param4))
         {
            return;
         }
         ++this.msgId;
         var _loc11_:String = ChatType.getChannelName(param1);
         var _loc12_:String = ChatUtil.formatMessage(this.msgId,param1,_loc11_,param3,param4,param5,param6,param7,param9);
         var _loc13_:Object = {
            "recordId":this.msgId,
            "position":param2,
            "type":param1,
            "content":_loc12_,
            "recordTag":param7,
            "playId":param8,
            "level":param10
         };
         switch(param2)
         {
            case MessagePosition.MISC:
               this.chatRecord1.push(_loc13_);
               break;
            case MessagePosition.GENERAL:
               this.chatRecord2.push(_loc13_);
               break;
            case MessagePosition.WHISPER:
               this.chatRecord3.push(_loc13_);
               break;
            case MessagePosition.PARTY:
               this.chatRecord4.push(_loc13_);
               break;
            case MessagePosition.GUILD:
               this.chatRecord5.push(_loc13_);
               break;
            case MessagePosition.WORLD:
               this.chatRecord6.push(_loc13_);
         }
         this.chatRecord.push(_loc13_);
         this.putMsgIntoTroop(_loc13_);
         if(this.channels_dic[param2] != ChatType.CHANNELS[0] && this.channels_dic[param2] != ChatType.CHANNELS[1] && this.channels_dic[param2] != ChatType.CHANNELS[5] && !param5 && this.selectedTabBtn.text != this.channels_dic[param2])
         {
            if(this.shanArr[param1] == null)
            {
               _loc14_ = new ShandongBtnF();
               _loc14_.x = this.getInfoChannelTab(_loc11_).x - 1;
               _loc14_.y = this.getInfoChannelTab(_loc11_).y - 2;
               _loc14_.tf.text = _loc11_;
               _loc14_.mouseEnabled = false;
               _loc14_.buttonMode = true;
               _loc14_.mouseChildren = false;
               addChild(_loc14_);
               this.shanArr[param1] = _loc14_;
            }
         }
      }
      
      private function getInfoChannelTab(param1:String) : *
      {
         var _loc2_:int = 0;
         while(_loc2_ < this.tabBtns.length)
         {
            if(this.tabBtns[_loc2_].text == param1)
            {
               return this.tabBtns[_loc2_];
            }
            _loc2_++;
         }
      }
      
      public function removeChannelMenu() : void
      {
         if(Boolean(this.channelMenu) && this.contains(this.channelMenu))
         {
            this.removeChild(this.channelMenu);
            this.channelMenu = null;
         }
      }
      
      private function onTabBtnClick(param1:MouseEvent) : void
      {
         this.setDefaultTabBtn(param1.currentTarget as MButton3);
      }
      
      public function get playerListWindow() : *
      {
         return API.ui.content.TroopWindow;
      }
      
      private function onInHand(param1:FocusEvent) : void
      {
         IME.enabled = true;
      }
      
      private function checkTime() : Boolean
      {
         var _loc1_:Date = new Date();
         var _loc2_:Number = _loc1_.getTime() - this.lastMsgTime.getTime();
         this.lastMsgTime = _loc1_;
         if(_loc2_ > 1000)
         {
            return true;
         }
         return false;
      }
      
      private function onMouseOver(param1:Event) : void
      {
         if(!(param1.target is BaseButton) && !(param1.target is LabelButton))
         {
            API.world.startGlobalMouseCapture();
         }
      }
      
      private function __onTick(param1:TimerEvent) : void
      {
         if(this.msgTroop.length > 0)
         {
            this.addMsgToContentPane(this.msgTroop.shift());
         }
      }
   }
}

