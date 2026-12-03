package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.attribute.SubAttrType;
   import com.mxw.roles.AbstractLifeObject;
   import com.mxw.roles.avatar.PortraitHead;
   import com.mxw.uifl.api.IDetailsWindow;
   import com.mxw.uifl.base.controls.MBar;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MPopupMenu;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.events.MPopupMenuEvent;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.familly.FamillyManager;
   import com.mxw.uifl.controls.friends.ShituList;
   import com.mxw.uifl.controls.marry.MarryTableManager;
   import com.mxw.uifl.controls.muyedazhan.MuYeDaZhanManager;
   import com.mxw.uifl.events.ChatEvent;
   import com.mxw.uifl.events.FriendPaneEvent;
   import com.mxw.uifl.events.TradeWindowEvent;
   import com.mxw.uifl.events.TroopWindowEvent;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   import flash.utils.Dictionary;
   
   public class DetailsWindow extends Sprite implements IDetailsWindow
   {
      
      public var _level:TextField;
      
      public var jinyingDic:Dictionary;
      
      public var selectDatumBtn:MButton3;
      
      public var mobJingYingInfo:TextField;
      
      private var btns:Array;
      
      public var whisperBtn:MButton3;
      
      public var troopBtn:MButton3;
      
      private var popupMenu:MPopupMenu;
      
      private var btnTips:Array;
      
      public var addFriendBtn:MButton3;
      
      public var tradeBtn:MButton3;
      
      public var _name:TextField;
      
      private var _hpBar:MBar;
      
      public var jingyingInfoColorArr:Dictionary;
      
      public var iconMc:Sprite;
      
      private var _mpBar:MBar;
      
      private var _value:*;
      
      private var menuNameArr:Array = [];
      
      public var menuBtn:MButton3;
      
      private var debuffBg:Sprite;
      
      private var debuffIconLayer:Sprite;
      
      private var debuffTarget:AbstractLifeObject;
      
      private var debuffCells:Array = [];
      
      private var debuffStateKey:String = "";
      
      private var hasCustomPosition:Boolean = false;
      
      public function DetailsWindow()
      {
         super();
         this.menuBtn = BaseUtil.getButtonBySkin(CN.MENU_BUTTON_SKIN);
         this.menuBtn.x = 141;
         this.menuBtn.y = 42;
         addChild(this.menuBtn);
         this.init();
      }
      
      public function updateHpBy(param1:int) : void
      {
         this._hpBar.updateHpBy(param1);
      }
      
      private function init() : void
      {
         this.selectDatumBtn.isDelay = this.whisperBtn.isDelay = this.tradeBtn.isDelay = this.addFriendBtn.isDelay = this.troopBtn.isDelay = true;
         this.btns = [this.selectDatumBtn,this.tradeBtn,this.addFriendBtn,this.troopBtn,this.whisperBtn,this.menuBtn];
         this.btnTips = [CN.POPUP_QUERY,CN.POPUT_TRADE,CN.POPUP_FRIEND,CN.TROOP_INVITE_BUTTON,CN.PRIVATELY_CHAT,CN.REPLENISH_MENU];
         this._hpBar = new MBarHPF();
         this._hpBar.label.text = "";
         this._hpBar.setBarStartXToZero();
         this._hpBar.width = 113;
         this._hpBar.x = 62;
         this._hpBar.y = 19;
         this._mpBar = new MBarMPF();
         this._mpBar.label.text = "";
         this._mpBar.width = 113;
         this._mpBar.setBarStartXToZero();
         this._mpBar.x = 62;
         this._mpBar.y = 31;
         addChild(this._hpBar);
         addChild(this._mpBar);
         this.iconMc.addEventListener(MouseEvent.CLICK,this.onClickHead);
         var _loc1_:int = 0;
         while(_loc1_ < this.btns.length)
         {
            MToolTipText.createToolTip(PopUpMananger.stage,this.btns[_loc1_],this.btnTips[_loc1_]);
            _loc1_++;
         }
         this.selectDatumBtn.addEventListener(MouseEvent.CLICK,this.onClickSelectDatumBtn,false,0,true);
         this.whisperBtn.addEventListener(MouseEvent.CLICK,this._whisper,false,0,true);
         this.tradeBtn.addEventListener(MouseEvent.CLICK,this._trade,false,0,true);
         this.addFriendBtn.addEventListener(MouseEvent.CLICK,this._addFriend,false,0,true);
         this.troopBtn.addEventListener(MouseEvent.CLICK,this._troop,false,0,true);
         this.menuBtn.addEventListener(MouseEvent.CLICK,this._menu,false,0,true);
         this.mobJingYingInfo = new TextField();
         this.mobJingYingInfo.filters = BaseUtil.getGlowFilter();
         this.mobJingYingInfo.x = this._hpBar.x;
         this.mobJingYingInfo.y = this.selectDatumBtn.y;
         this.mobJingYingInfo.autoSize = TextFieldAutoSize.LEFT;
         this.mobJingYingInfo.mouseEnabled = false;
         addChild(this.mobJingYingInfo);
         this.debuffBg = new Sprite();
         this.debuffBg.mouseEnabled = this.debuffBg.mouseChildren = false;
         addChild(this.debuffBg);
         this.debuffIconLayer = new Sprite();
         this.debuffIconLayer.mouseEnabled = this.debuffIconLayer.mouseChildren = false;
         addChild(this.debuffIconLayer);
         this.setDebuffPaneVisible(false);
         addEventListener(Event.ENTER_FRAME,this.onEnterFrame,false,0,true);
         addEventListener(Event.REMOVED_FROM_STAGE,this.onRemovedFromStage,false,0,true);
         addEventListener(MouseEvent.MOUSE_DOWN,this.onMouseDownHandler,false,0,true);
         this.createDictionary();
         this.jingyingInfoColorArr = new Dictionary();
         this.jingyingInfoColorArr[SubAttrType.MONEY] = "EDF1CC";
         this.jingyingInfoColorArr[SubAttrType.MAXHP] = "D8A276";
         this.jingyingInfoColorArr[SubAttrType.MAXMP] = "D8A276";
         this.jingyingInfoColorArr[SubAttrType.MAXTP] = "D8A276";
         this.jingyingInfoColorArr[SubAttrType.ATK] = "AA2327";
         this.jingyingInfoColorArr[SubAttrType.DEF] = "53B352";
         this.jingyingInfoColorArr[SubAttrType.BSK] = "C783BC";
         this.jingyingInfoColorArr[SubAttrType.AVD] = "9CC1CA";
         this.jingyingInfoColorArr[SubAttrType.FIX_ATK_RATE] = "FF0000";
      }
      
      public function setHp(param1:int, param2:int) : void
      {
         this._hpBar.setData(param1 || 0,param2 || 0);
      }
      
      public function positionWindow() : void
      {
         if(this.hasCustomPosition)
         {
            this.keepWindowInStage();
         }
         else
         {
            this.x = Math.round((Config.STAGE_WIDTH - this.width) / 2);
            this.y = 0;
            this.keepWindowInStage();
         }
      }
      
      private function _addFriend(param1:MouseEvent) : void
      {
         var _loc2_:FriendPaneEvent = null;
         if(API.dataCenter.friendListData.isFriend(this._value.id))
         {
            MessageTipPane.getInstance().showMessage(CN.FRIEND_TIP_CHAR_IS_FRIEND_ALREADY);
         }
         else
         {
            _loc2_ = new FriendPaneEvent(FriendPaneEvent.ADD_FRIEND);
            _loc2_.groupName = "";
            _loc2_.friendName = this._value.name;
            _loc2_.friendId = this._value.id;
            EventManager.dispatchEvent(_loc2_);
         }
      }
      
      public function setMp(param1:int, param2:int) : void
      {
         this._hpBar.setData(param1 || 0,param2 || 0);
      }
      
      public function setData(param1:Object) : void
      {
         var _loc2_:int = 0;
         var _loc3_:uint = 0;
         var _loc4_:String = null;
         if(param1)
         {
            this._value = param1;
            this.hideBtn(param1.type);
            this.setPic();
            if(param1.name)
            {
               this._name.text = param1.name;
            }
            this._name.textColor = 16777215;
            this._name.filters = BaseUtil.getGlowFilter(0);
            if(param1.level)
            {
               if(param1.level == "")
               {
                  this._level.text = "";
               }
               else
               {
                  this._level.text = "LV." + param1.level;
               }
            }
            this._level.textColor = 16747008;
            this._level.filters = BaseUtil.getGlowFilter(0);
            if(param1.type == 2)
            {
               this._hpBar.setBarStartXToZero();
               this._mpBar.setBarStartXToZero();
               this._hpBar.setData(-1,-1);
               this._mpBar.setData(-1,-1);
            }
            else if(param1.hp != -1)
            {
               this._hpBar.setData(Number(param1.hp) || 0,Number(param1.maxHp) || 0);
               this._mpBar.setData(Number(param1.mp) || 0,Number(param1.maxMp) || 0);
            }
            this.setJingyingInfo();
            if(MuYeDaZhanManager.getInstance().isInMuYeDaZhan)
            {
               if(param1.hasOwnProperty("objid"))
               {
                  _loc2_ = MuYeDaZhanManager.getInstance().getPlayerZhenYing(param1.objid);
                  if(_loc2_ == -1)
                  {
                     return;
                  }
                  _loc3_ = _loc2_ == 1 ? UIConfig.UI_YELLOW : UIConfig.UI_BLUE;
                  this.setNameColor(_loc3_);
                  _loc4_ = _loc2_ == MuYeDaZhanManager.TEAM_1 ? LangUtil.get("KUAFU3V3_HUANGDUI") : LangUtil.get("KUAFU3V3_LANDUI");
                  this._name.text = _loc4_;
               }
            }
         }
         this.syncDebuffTarget();
      }
      
      private function createDictionary() : void
      {
         this.jinyingDic = new Dictionary();
         this.jinyingDic[SubAttrType.MONEY] = CN.DETAILS_TIMES_MONEY;
         this.jinyingDic[SubAttrType.MAXHP] = CN.DETAILS_TIMES_MAXHP;
         this.jinyingDic[SubAttrType.MAXMP] = CN.DETAILS_TIMES_MAXMP;
         this.jinyingDic[SubAttrType.MAXTP] = CN.DETAILS_TIMES_MAXTP;
         this.jinyingDic[SubAttrType.ATK] = CN.DETAILS_TIMES_ATK;
         this.jinyingDic[SubAttrType.DEF] = CN.DETAILS_TIMES_DEF;
         this.jinyingDic[SubAttrType.BSK] = CN.DETAILS_TIMES_BSK;
         this.jinyingDic[SubAttrType.AVD] = CN.DETAILS_TIMES_AVD;
         this.jinyingDic[SubAttrType.FIX_ATK_RATE] = CN.DETAILS_TIMES_VIO;
      }
      
      private function hideBtn(param1:int) : void
      {
         if(param1 == 1)
         {
            this.selectDatumBtn.visible = this.whisperBtn.visible = this.tradeBtn.visible = this.addFriendBtn.visible = this.troopBtn.visible = this.menuBtn.visible = true;
         }
         else
         {
            this.selectDatumBtn.visible = this.whisperBtn.visible = this.tradeBtn.visible = this.addFriendBtn.visible = this.troopBtn.visible = this.menuBtn.visible = false;
         }
         this.refreshDebuffIcons();
      }
      
      private function _menu(param1:MouseEvent) : void
      {
         if(Boolean(this.popupMenu) && Boolean(this.popupMenu.parent))
         {
            this.removeChild(this.popupMenu);
            this.popupMenu = null;
         }
         else
         {
            if(API.dataCenter.stats.level < ShituList.LIMIT_LEVEL && this._value.level >= ShituList.LIMIT_LEVEL && !Config.SHITU_OFF)
            {
               this.menuNameArr = [CN.JIZU,CN.ZENGHUA,CN.QIUHUN,CN.TROOP_MENU_STALL,CN.DETAILS_SHUANG_XIU,LangUtil.get("BAISHI_TEXT")];
            }
            else if(API.dataCenter.stats.level >= ShituList.LIMIT_LEVEL && this._value.level < ShituList.LIMIT_LEVEL && !Config.SHITU_OFF)
            {
               this.menuNameArr = [CN.JIZU,CN.ZENGHUA,CN.QIUHUN,CN.TROOP_MENU_STALL,CN.DETAILS_SHUANG_XIU,LangUtil.get("SHOUTU_TEXT")];
            }
            else
            {
               this.menuNameArr = [CN.JIZU,CN.ZENGHUA,CN.QIUHUN,CN.TROOP_MENU_STALL,CN.DETAILS_SHUANG_XIU];
            }
            this.popupMenu = new MPopupMenu(this.menuNameArr);
            this.popupMenu.x = this.menuBtn.x;
            this.popupMenu.y = this.menuBtn.y + this.menuBtn.height;
            this.popupMenu.addEventListener(MPopupMenuEvent.UI_MENU_ITEM_CLICK,this.onClickPopupMenu);
            addChild(this.popupMenu);
         }
         param1.stopImmediatePropagation();
      }
      
      private function onClickPopupMenu(param1:MPopupMenuEvent) : void
      {
         switch(param1.itemText)
         {
            case CN.JIZU:
               FamillyManager.getInstance().invateToJoinFamilly(this._value.id);
               break;
            case CN.ZENGHUA:
               if(Config.openZengHua)
               {
                  MarryTableManager.getInstance().openMarryZengHuaWindow(this._value.id,this._value.name,this._value.face,this._value.level);
               }
               break;
            case CN.QIUHUN:
               SwitchController.requestWedding(this._value.id);
               break;
            case CN.TROOP_MENU_STALL:
               API.ui.viewStall(this._value.id);
               break;
            case CN.DETAILS_SHUANG_XIU:
               API.healHandler.requestToDoubleHeal(this._value.id);
               break;
            case LangUtil.get("BAISHI_TEXT"):
               API.client.Tutor_requestApplyTutor(this._value.id);
               break;
            case LangUtil.get("SHOUTU_TEXT"):
               API.client.Tutor_requestApplyStudent(this._value.id);
         }
      }
      
      private function _whisper(param1:MouseEvent) : void
      {
         var _loc2_:ChatEvent = new ChatEvent(ChatEvent.CHECK_ONLINE);
         _loc2_.playName = this._value.name;
         EventManager.dispatchEvent(_loc2_);
      }
      
      private function setPic() : void
      {
         var _loc1_:PortraitHead = null;
         var _loc2_:DisplayObject = null;
         while(this.iconMc.numChildren > 1)
         {
            _loc2_ = this.iconMc.getChildAt(this.iconMc.numChildren - 1);
            this.iconMc.removeChild(_loc2_);
            _loc2_ = null;
         }
         switch(this._value.type)
         {
            case 0:
               _loc1_ = new PortraitHead(true,-1,-1,PortraitHead.TYPE_MONSTER);
               _loc1_.skin = this._value.id;
               break;
            case 1:
               _loc1_ = new PortraitHead(true,62,62,PortraitHead.TYPE_CHAR);
               _loc1_.skin = this._value.face;
               break;
            case 2:
               _loc1_ = new PortraitHead(true,-1,-1,PortraitHead.TYPE_NPC);
               _loc1_.skin = this._value.id;
               break;
            case 3:
               _loc1_ = new PortraitHead(true,-1,-1,PortraitHead.TYPE_FLAG);
               _loc1_.skin = this._value.id;
               break;
            case 4:
               _loc1_ = new PortraitHead(true,62,62,PortraitHead.TYPE_CHAR);
               _loc1_.skin = this._value.face;
               break;
            case 5:
               _loc1_ = new PortraitHead(true,-1,-1,PortraitHead.TYPE_TABLE);
               _loc1_.skin = this._value.id;
         }
         if(_loc1_)
         {
            _loc1_.x = this.iconMc.width >> 1;
            _loc1_.y = this.iconMc.height >> 1;
            this.iconMc.addChild(_loc1_);
         }
      }
      
      private function setJingyingInfo() : void
      {
         var _loc1_:String = null;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:String = null;
         var _loc6_:int = 0;
         this.mobJingYingInfo.htmlText = "";
         if(Boolean(this._value.jingying) && this._value.jingying.length > 0)
         {
            _loc2_ = 0;
            _loc3_ = 0;
            while(_loc3_ < this._value.jingying.length)
            {
               _loc4_ = int(this._value.jingying[_loc3_].attrType);
               _loc5_ = this.jinyingDic[_loc4_];
               if(_loc4_ != SubAttrType.FIX_ATK_RATE)
               {
                  _loc6_ = int(this._value.jingying[_loc3_].value);
                  _loc2_ += _loc6_;
                  _loc1_ = "[" + _loc6_ + _loc5_ + "]";
               }
               else
               {
                  _loc1_ = "[" + _loc5_ + "]";
               }
               this.mobJingYingInfo.htmlText += "<font color=\"#" + this.jingyingInfoColorArr[_loc4_] + "\">" + _loc1_ + "</font>";
               _loc3_++;
            }
            if(_loc2_ > 1)
            {
               _loc1_ = "[" + _loc2_ + CN.DETAILS_TIMES_JINGYAN + "]";
               this.mobJingYingInfo.htmlText += "<font color=\"#ffffff\">" + _loc1_ + "</font>";
            }
         }
      }
      
      private function onClickSelectDatumBtn(param1:MouseEvent) : void
      {
         API.ui.clickCharacter(this._value.id);
      }
      
      private function _troop(param1:MouseEvent) : void
      {
         var _loc2_:TroopWindowEvent = new TroopWindowEvent(TroopWindowEvent.INVITE);
         _loc2_.charName = this._value.name;
         EventManager.dispatchEvent(_loc2_);
      }
      
      private function setNameColor(param1:uint) : void
      {
         this._name.textColor = param1;
      }
      
      private function _trade(param1:MouseEvent) : void
      {
         var _loc2_:TradeWindowEvent = new TradeWindowEvent(TradeWindowEvent.TRADE_INVITE);
         _loc2_.charId = this._value.id;
         EventManager.dispatchEvent(_loc2_);
      }
      
      private function onClickHead(param1:MouseEvent) : void
      {
         API.targetHandler.cancelTarget();
      }
      
      private function onMouseDownHandler(param1:MouseEvent) : void
      {
         var _loc2_:DisplayObject = param1.target as DisplayObject;
         var _loc3_:Rectangle = null;
         if(!this.canStartDrag(_loc2_))
         {
            return;
         }
         if(parent)
         {
            parent.setChildIndex(this,parent.numChildren - 1);
         }
         _loc3_ = this.getDragBounds();
         this.startDrag(false,_loc3_);
         if(stage)
         {
            stage.addEventListener(MouseEvent.MOUSE_UP,this.onMouseUpHandler,false,0,true);
         }
         else if(PopUpMananger.stage)
         {
            PopUpMananger.stage.addEventListener(MouseEvent.MOUSE_UP,this.onMouseUpHandler,false,0,true);
         }
      }
      
      private function canStartDrag(param1:DisplayObject) : Boolean
      {
         var _loc2_:MButton3 = null;
         if(!param1)
         {
            return false;
         }
         if(param1 is MButton3)
         {
            return false;
         }
         for each(_loc2_ in this.btns)
         {
            if(Boolean(_loc2_) && _loc2_.contains(param1))
            {
               return false;
            }
         }
         if(Boolean(this.iconMc) && (param1 == this.iconMc || this.iconMc.contains(param1)))
         {
            return false;
         }
         if(Boolean(this.popupMenu) && (param1 == this.popupMenu || this.popupMenu.contains(param1)))
         {
            return false;
         }
         return true;
      }
      
      private function onMouseUpHandler(param1:MouseEvent) : void
      {
         this.stopDrag();
         this.keepWindowInStage();
         this.hasCustomPosition = true;
         if(stage)
         {
            stage.removeEventListener(MouseEvent.MOUSE_UP,this.onMouseUpHandler);
         }
         if(PopUpMananger.stage)
         {
            PopUpMananger.stage.removeEventListener(MouseEvent.MOUSE_UP,this.onMouseUpHandler);
         }
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.stopDrag();
         if(stage)
         {
            stage.removeEventListener(MouseEvent.MOUSE_UP,this.onMouseUpHandler);
         }
         if(PopUpMananger.stage)
         {
            PopUpMananger.stage.removeEventListener(MouseEvent.MOUSE_UP,this.onMouseUpHandler);
         }
      }
      
      private function getDragBounds() : Rectangle
      {
         return new Rectangle(0,0,Math.max(0,Config.STAGE_WIDTH - this.width),Math.max(0,Config.STAGE_HEIGHT - this.height));
      }
      
      private function keepWindowInStage() : void
      {
         var _loc1_:Rectangle = this.getDragBounds();
         if(this.x < _loc1_.x)
         {
            this.x = _loc1_.x;
         }
         else if(this.x > _loc1_.right)
         {
            this.x = _loc1_.right;
         }
         if(this.y < _loc1_.y)
         {
            this.y = _loc1_.y;
         }
         else if(this.y > _loc1_.bottom)
         {
            this.y = _loc1_.bottom;
         }
      }
      
      private function onEnterFrame(param1:Event) : void
      {
         this.syncDebuffTarget();
         this.checkDebuffLayoutDirty();
         this.updateDebuffTimeLabels();
      }
      
      private function syncDebuffTarget() : void
      {
         var _loc1_:AbstractLifeObject = API.targetHandler == null ? null : API.targetHandler.viewTarget;
         var _loc2_:int = 0;
         if(this._value)
         {
            _loc2_ = this._value.hasOwnProperty("objectId") ? int(this._value.objectId) : int(this._value.id);
         }
         if(!this._value || this._value.type != 1 && this._value.type != 4 || !_loc1_ || _loc2_ != _loc1_.objectId)
         {
            _loc1_ = null;
         }
         if(this.debuffTarget == _loc1_)
         {
            return;
         }
         this.debuffTarget = _loc1_;
         this.debuffStateKey = "";
         this.refreshDebuffIcons();
      }
      
      private function checkDebuffLayoutDirty() : void
      {
         var _loc1_:Array = null;
         var _loc2_:Object = null;
         var _loc3_:Array = null;
         var _loc4_:String = null;
         if(!this.debuffTarget)
         {
            return;
         }
         _loc1_ = this.debuffTarget.getDebuffInfos();
         _loc3_ = [];
         for each(_loc2_ in _loc1_)
         {
            _loc3_.push(_loc2_["type"] + "_" + _loc2_["id"]);
         }
         _loc4_ = _loc3_.join("|");
         if(this.debuffStateKey != _loc4_)
         {
            this.debuffStateKey = _loc4_;
            this.refreshDebuffIcons();
         }
      }
      
      private function refreshDebuffIcons() : void
      {
         var _loc1_:Array = null;
         var _loc2_:Object = null;
         var _loc3_:Sprite = null;
         var _loc4_:Object = this.getDebuffPaneBounds();
         var _loc5_:MovieClip = null;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc10_:int = 6;
         var _loc11_:int = 6;
         var _loc12_:int = 28;
         var _loc13_:int = 42;
         var _loc14_:int = 28;
         while(this.debuffIconLayer.numChildren > 0)
         {
            this.debuffIconLayer.removeChildAt(0);
         }
         this.debuffCells = [];
         this.debuffStateKey = "";
         if(!this.debuffTarget)
         {
            this.setDebuffPaneVisible(false);
            return;
         }
         _loc1_ = this.debuffTarget.getDebuffInfos();
         if(!_loc1_ || _loc1_.length < 1)
         {
            this.setDebuffPaneVisible(false);
            return;
         }
         this.debuffStateKey = "";
         for each(_loc2_ in _loc1_)
         {
            this.debuffStateKey += _loc2_["type"] + "_" + _loc2_["id"] + "|";
         }
         _loc7_ = 5;
         this.drawDebuffBackground(_loc1_.length,_loc4_.x,_loc4_.y,_loc7_,_loc8_,_loc9_,_loc10_,_loc11_,_loc12_,_loc13_,_loc14_);
         this.debuffIconLayer.x = _loc4_.x + _loc8_ + _loc10_;
         this.debuffIconLayer.y = _loc4_.y + 2;
         for each(_loc2_ in _loc1_)
         {
            _loc3_ = this.createDebuffCell(_loc2_);
            _loc6_ = this.debuffCells.length % _loc7_;
            _loc3_.x = _loc6_ * _loc12_;
            _loc3_.y = int(this.debuffCells.length / _loc7_) * _loc13_;
            this.debuffIconLayer.addChild(_loc3_);
            _loc5_ = Boolean(_loc2_["isPetSkill"]) ? PicTool.getPetSkillPic(_loc2_["id"]) : PicTool.getSkillPic(_loc2_["id"]);
            _loc5_.width = _loc5_.height = _loc14_;
            _loc3_.addChildAt(_loc5_,0);
            this.debuffCells.push({
               "holder":_loc3_,
               "tf":_loc3_.getChildByName("timeTf"),
               "data":_loc2_
            });
         }
         this.updateDebuffTimeLabels();
         this.setDebuffPaneVisible(true);
      }
      
      private function getDebuffPaneBounds() : Object
      {
         var _loc1_:MButton3 = null;
         var _loc2_:Number = this._hpBar.x;
         var _loc3_:Number = this.menuBtn.x + this.menuBtn.width;
         var _loc4_:Boolean = false;
         var _loc5_:Number = 0;
         for each(_loc1_ in this.btns)
         {
            if(Boolean(_loc1_) && _loc1_.visible)
            {
               if(!_loc4_)
               {
                  _loc2_ = _loc1_.x;
                  _loc3_ = _loc1_.x + _loc1_.width;
                  _loc5_ = _loc1_.y + _loc1_.height;
                  _loc4_ = true;
               }
               else
               {
                  _loc2_ = Math.min(_loc2_,_loc1_.x);
                  _loc3_ = Math.max(_loc3_,_loc1_.x + _loc1_.width);
                  _loc5_ = Math.max(_loc5_,_loc1_.y + _loc1_.height);
               }
            }
         }
         return {
            "x":_loc2_,
            "y":_loc5_ + 2,
            "width":_loc3_ - _loc2_
         };
      }
      
      private function drawDebuffBackground(param1:int, param2:Number, param3:Number, param4:int, param5:int, param6:int, param7:int, param8:int, param9:int, param10:int, param11:int) : void
      {
         var _loc12_:int = 0;
         var _loc13_:int = 0;
         var _loc14_:int = 0;
         var _loc15_:Number = Number(NaN);
         var _loc16_:Number = Number(NaN);
         this.debuffBg.graphics.clear();
         this.debuffBg.graphics.lineStyle(1,6905687,0.85);
         this.debuffBg.graphics.beginFill(983567,0.78);
         _loc12_ = Math.ceil(param1 / param4);
         _loc13_ = 0;
         while(_loc13_ < _loc12_)
         {
            _loc14_ = Math.min(param4,param1 - _loc13_ * param4);
            _loc15_ = param2 + param5;
            _loc16_ = param3 + param6 + _loc13_ * param10;
            this.debuffBg.graphics.drawRoundRect(_loc15_,_loc16_,_loc14_ * param9 + param7 + param8,param11,param11,param11);
            _loc13_++;
         }
         this.debuffBg.graphics.endFill();
      }
      
      private function createDebuffCell(param1:Object) : Sprite
      {
         var _loc2_:Sprite = new Sprite();
         var _loc3_:TextField = new TextField();
         var _loc4_:TextFormat = new TextFormat(null,11,16777215,true,null,null,null,null,TextFormatAlign.CENTER);
         _loc2_.mouseEnabled = _loc2_.mouseChildren = false;
         _loc2_.graphics.beginFill(0,0);
         _loc2_.graphics.drawRect(0,0,28,40);
         _loc2_.graphics.endFill();
         _loc3_.name = "timeTf";
         _loc3_.defaultTextFormat = _loc4_;
         _loc3_.setTextFormat(_loc4_);
         _loc3_.width = 28;
         _loc3_.height = 16;
         _loc3_.x = 0;
         _loc3_.y = 6;
         _loc3_.textColor = 16777215;
         _loc3_.filters = BaseUtil.getGlowFilter(0);
         _loc3_.mouseEnabled = false;
         _loc3_.selectable = false;
         _loc3_.multiline = false;
         _loc3_.embedFonts = false;
         _loc2_.addChild(_loc3_);
         return _loc2_;
      }
      
      private function updateDebuffTimeLabels() : void
      {
         var _loc1_:Array = null;
         var _loc2_:Object = null;
         var _loc3_:Object = null;
         var _loc4_:TextField = null;
         var _loc5_:Object = {};
         if(!this.debuffCells || this.debuffCells.length < 1 || !this.debuffTarget)
         {
            return;
         }
         _loc1_ = this.debuffTarget.getDebuffInfos();
         for each(_loc2_ in _loc1_)
         {
            _loc5_[_loc2_["type"] + "_" + _loc2_["id"]] = _loc2_;
         }
         for each(_loc3_ in this.debuffCells)
         {
            _loc4_ = _loc3_["tf"] as TextField;
            if(_loc4_)
            {
               _loc2_ = _loc5_[_loc3_["data"]["type"] + "_" + _loc3_["data"]["id"]];
               _loc4_.text = this.formatDebuffRemain(_loc2_ ? Number(_loc2_["remainTime"]) : -1);
               _loc4_.y = Math.round((28 - (_loc4_.textHeight + 4)) / 2);
            }
         }
      }
      
      private function formatDebuffRemain(param1:Number) : String
      {
         if(param1 < 0 || param1 > 210000000)
         {
            return "";
         }
         return (param1 / 1000).toFixed(1);
      }
      
      private function setDebuffPaneVisible(param1:Boolean) : void
      {
         this.debuffBg.visible = this.debuffIconLayer.visible = param1;
         if(!param1)
         {
            this.debuffBg.graphics.clear();
         }
      }
   }
}

