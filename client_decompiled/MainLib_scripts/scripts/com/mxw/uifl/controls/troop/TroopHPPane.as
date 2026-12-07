package com.mxw.uifl.controls.troop
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MPopupMenu;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.events.MPopupMenuEvent;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.marry.MarryTableManager;
   import com.mxw.uifl.events.ChatEvent;
   import com.mxw.uifl.events.FriendPaneEvent;
   import com.mxw.uifl.events.TradeWindowEvent;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.text.TextFormat;
   import flash.utils.Dictionary;
   import flash.utils.Timer;
   
   public class TroopHPPane extends MWindow
   {
      
      private static const CELL_HEIGHT:int = 45;
      
      private var listContainer:Sprite;
      
      private var _data:Array;
      
      private var nextY:int;
      
      private var _height:Number;
      
      private var _timer:Timer;
      
      public var titleBar:Sprite;
      
      public var titleText:MLabel;
      
      private var _popupMenu:MPopupMenu;
      
      public var expendBtn:MButton3;
      
      private var _selectedChar:Object;
      
      private var _dataDic:Dictionary;
      
      private var _isDouble:Boolean = false;
      
      public function TroopHPPane()
      {
         this.creatChildren();
         super();
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.color = 11910608;
         _loc1_.align = "center";
         _loc1_.bold = true;
         this.titleText.text = CN.TROOP_TITLE;
         this.titleText.textFormat = _loc1_;
         this.titleText.mouseEnabled = this.titleText.textField.mouseWheelEnabled = false;
         this.expendBtn.addEventListener(MouseEvent.CLICK,this.__expend,false,0,true);
         this.expendBtn.selected = true;
         startDragY = this.titleBar.height;
         this.listContainer = new Sprite();
         this.listContainer.graphics.beginFill(0,0);
         this.listContainer.graphics.drawRect(0,0,164,CELL_HEIGHT);
         this.listContainer.graphics.endFill();
         this.listContainer.y = this.titleBar.height;
         addChild(this.listContainer);
         this.height = this.titleBar.height + this.listContainer.height;
         this._data = [];
         this._dataDic = new Dictionary();
         this._popupMenu = new MPopupMenu([CN.FRIEND_PRIVATE,CN.FRIEND_QUERY,CN.TROOP_MENU_ADD_FRIEND,CN.TROOP_MENU_TRADE,CN.TROOP_MENU_STALL,CN.ZENGHUA],50);
         this._popupMenu.addEventListener(MPopupMenuEvent.UI_MENU_ITEM_CLICK,this.__onMenuHandler,false,0,true);
         this._timer = new Timer(250,1);
         this._timer.addEventListener(TimerEvent.TIMER_COMPLETE,this.onTimerHand);
      }
      
      public function updateMemStatus(param1:int, param2:Boolean = true) : void
      {
         var _loc3_:TroopHPPaneCell = this._dataDic[param1];
         if(_loc3_)
         {
            _loc3_.updateStatus(param2);
         }
      }
      
      private function formatData(param1:Object, param2:Boolean = true) : Object
      {
         var _loc7_:Boolean = false;
         var _loc3_:int = param1.hasOwnProperty("hp") ? int(param1.hp) : 0;
         var _loc4_:int = param1.hasOwnProperty("maxHp") ? int(param1.maxHp) : 0;
         var _loc5_:int = param1.hasOwnProperty("mp") ? int(param1.mp) : 0;
         var _loc6_:int = param1.hasOwnProperty("maxMp") ? int(param1.maxMp) : 0;
         if(param2)
         {
            _loc7_ = param1.hasOwnProperty("isInSameMap") ? Boolean(param1.isInSameMap) : true;
         }
         else
         {
            _loc7_ = param2;
         }
         return {
            "id":param1.id,
            "name":param1.name,
            "face":param1.face,
            "gender":param1.gender,
            "level":param1.level,
            "jobId":param1.jobId,
            "job":param1.job,
            "family":param1.family,
            "mapId":param1.mapId,
            "isCaptain":param1.isCaptain,
            "isOnline":param1.isOnline,
            "hp":_loc3_,
            "maxHp":_loc4_,
            "mp":_loc5_,
            "maxMp":_loc6_,
            "isInSameMap":_loc7_
         };
      }
      
      public function updateSingleData(param1:int, param2:int, param3:int, param4:int, param5:int) : void
      {
         var _loc6_:TroopHPPaneCell = this._dataDic[param1];
         if(_loc6_)
         {
            _loc6_.updateHp(param2,param3,param4,param5);
         }
      }
      
      private function onTimerHand(param1:TimerEvent) : void
      {
         if(Boolean(!this._isDouble) && Boolean(this._selectedChar) && this._selectedChar.id != API.dataCenter.stats.id)
         {
            addChild(this._popupMenu);
         }
         this._isDouble = false;
      }
      
      private function setPackStatus() : void
      {
         this.height = this.titleBar.height + this.listContainer.height;
         if(this._data.length == 0 && Boolean(parent))
         {
            parent.removeChild(this);
         }
      }
      
      override public function set isDrag(param1:Boolean) : void
      {
         _isDrag = param1;
         if(param1)
         {
            if(!this.titleBar.hasEventListener(MouseEvent.MOUSE_DOWN))
            {
               this.titleBar.addEventListener(MouseEvent.MOUSE_DOWN,onMouseDownHandler);
            }
         }
         else if(this.titleBar.hasEventListener(MouseEvent.MOUSE_DOWN))
         {
            this.titleBar.removeEventListener(MouseEvent.MOUSE_DOWN,onMouseDownHandler);
         }
      }
      
      override public function set height(param1:Number) : void
      {
         this._height = param1;
      }
      
      private function filterMyself(param1:Array) : Array
      {
         var _loc2_:Object = null;
         var _loc3_:int = 0;
         for each(_loc2_ in param1)
         {
            _loc3_ = param1.indexOf(_loc2_);
            if(API.dataCenter.stats.id == _loc2_.id)
            {
               param1.splice(_loc3_,1);
            }
         }
         return param1;
      }
      
      public function updateTroopMemLevel(param1:int, param2:int) : void
      {
         var _loc3_:TroopHPPaneCell = this._dataDic[param1];
         if(_loc3_)
         {
            _loc3_.updateLevel(param2);
         }
      }
      
      private function __selectListItem(param1:MouseEvent) : void
      {
         var _loc3_:String = null;
         this._selectedChar = param1.currentTarget.data;
         this._popupMenu.x = mouseX;
         this._popupMenu.y = mouseY;
         var _loc2_:Object = {};
         for(_loc3_ in this._selectedChar)
         {
            _loc2_[_loc3_] = param1.target.data[_loc3_];
         }
         this._popupMenu.setData(_loc2_);
         this._timer.reset();
         this._timer.start();
      }
      
      private function createCell(param1:Object) : void
      {
         var _loc2_:TroopHPPaneCell = new TroopHPPaneCellF();
         _loc2_.data = param1;
         _loc2_.y = this.nextY;
         _loc2_.addEventListener(MouseEvent.CLICK,this.__selectListItem,false,0,true);
         this.listContainer.addChild(_loc2_);
         this._dataDic[param1.id] = _loc2_;
         this._data.push(param1);
         this.nextY += CELL_HEIGHT;
      }
      
      public function setData(param1:Array) : void
      {
         var _loc2_:Object = null;
         var _loc3_:Array = null;
         var _loc4_:Array = null;
         var _loc5_:int = 0;
         var _loc6_:TroopHPPaneCell = null;
         param1 = this.filterMyself(param1);
         if(this._data.length == 0)
         {
            for each(_loc2_ in param1)
            {
               this.createCell(this.formatData(_loc2_));
            }
         }
         else
         {
            _loc3_ = [];
            _loc4_ = [];
            _loc5_ = 0;
            while(_loc5_ < this._data.length)
            {
               if(this._data[_loc5_])
               {
                  _loc3_.push(this._data[_loc5_].id);
               }
               _loc5_++;
            }
            for each(_loc2_ in param1)
            {
               _loc4_.push(_loc2_.id);
            }
            _loc5_ = 0;
            while(_loc5_ < this._data.length)
            {
               if(Boolean(this._data[_loc5_]) && _loc4_.indexOf(this._data[_loc5_].id) == -1)
               {
                  this.removeCell(this._data[_loc5_].id);
               }
               _loc5_++;
            }
            for each(_loc2_ in param1)
            {
               if(_loc3_.indexOf(_loc2_.id) == -1)
               {
                  this.createCell(this.formatData(_loc2_));
               }
               _loc6_ = this._dataDic[_loc2_.id];
               if(_loc6_)
               {
                  _loc6_.updateLevel(_loc2_.level);
                  _loc6_.updateMap(_loc2_.mapId);
                  _loc6_.updateStatus(_loc2_.isInSameMap);
               }
            }
         }
         this.setPackStatus();
      }
      
      private function removeCell(param1:int) : void
      {
         var _loc3_:int = 0;
         var _loc2_:TroopHPPaneCell = this._dataDic[param1];
         if(_loc2_)
         {
            _loc3_ = _loc2_.y;
            delete this._dataDic[param1];
            this.listContainer.removeChild(_loc2_);
            this.drawLayoutPane(_loc3_);
            this.removeFromData(param1);
            this.nextY -= CELL_HEIGHT;
         }
      }
      
      private function drawLayoutPane(param1:int) : void
      {
         var _loc2_:* = undefined;
         for(_loc2_ in this._dataDic)
         {
            if(this._dataDic[_loc2_].y > param1)
            {
               this._dataDic[_loc2_].y -= CELL_HEIGHT;
            }
         }
      }
      
      private function removeFromData(param1:int) : void
      {
         var _loc2_:Object = null;
         for each(_loc2_ in this._data)
         {
            if(_loc2_.id == param1)
            {
               this._data.splice(this._data.indexOf(_loc2_),1);
            }
         }
      }
      
      override public function resize() : void
      {
         x = 0;
         y = 108;
      }
      
      public function changeTroopCaptain(param1:int) : void
      {
         var _loc2_:* = undefined;
         var _loc3_:TroopHPPaneCell = null;
         for(_loc2_ in this._dataDic)
         {
            this._dataDic[_loc2_].removeStarIcon();
         }
         _loc3_ = this._dataDic[param1];
         if(_loc3_)
         {
            _loc3_.addStarIcon();
         }
      }
      
      public function removeData() : void
      {
         var _loc1_:* = undefined;
         for(_loc1_ in this._dataDic)
         {
            delete this._dataDic[_loc1_];
         }
         BaseUtil.removeAllChild(this.listContainer);
         this._data = [];
         this.nextY = 0;
         this.setPackStatus();
         onCloseBtnClick(null);
      }
      
      override public function get height() : Number
      {
         return this._height;
      }
      
      private function creatChildren() : void
      {
         this.titleBar = new TroopHPPaneTitleSkinF();
         this.titleBar.width = 164;
         this.titleBar.height = 22;
         addChild(this.titleBar);
         this.expendBtn = new BranchButton();
         this.expendBtn.x = 144;
         this.expendBtn.y = 2;
         addChild(this.expendBtn);
         this.titleText = new MGlowLabel();
         this.titleText.adjustContent = false;
         this.titleText.width = this.titleBar.width;
         addChild(this.titleText);
      }
      
      public function updateTroopMemMap(param1:int, param2:int) : void
      {
         var _loc3_:TroopHPPaneCell = this._dataDic[param1];
         if(_loc3_)
         {
            _loc3_.updateMap(param2);
         }
      }
      
      private function __onMenuHandler(param1:MPopupMenuEvent) : void
      {
         var _loc2_:* = undefined;
         switch(param1.itemText)
         {
            case CN.FRIEND_PRIVATE:
               _loc2_ = new ChatEvent(ChatEvent.CHECK_ONLINE);
               _loc2_.playName = this._selectedChar.name;
               EventManager.dispatchEvent(_loc2_);
               break;
            case CN.FRIEND_QUERY:
               if(!this._selectedChar.isOnline)
               {
                  API.ui.addNotice(CN.replaceString(CN.CHAT_TIP_PLAYER_OFF_ONLINE,this._selectedChar.name));
               }
               else
               {
                  API.ui.clickCharacter(this._selectedChar.id);
               }
               break;
            case CN.TROOP_MENU_ADD_FRIEND:
               if(API.dataCenter.friendListData.isFriend(this._selectedChar.id))
               {
                  API.ui.addNotice(CN.FRIEND_TIP_CHAR_IS_FRIEND_ALREADY);
               }
               else
               {
                  _loc2_ = new FriendPaneEvent(FriendPaneEvent.ADD_FRIEND);
                  _loc2_.groupName = "";
                  _loc2_.friendName = this._selectedChar.name;
                  _loc2_.friendId = this._selectedChar.id;
                  EventManager.dispatchEvent(_loc2_);
               }
               break;
            case CN.TROOP_MENU_TRADE:
               _loc2_ = new TradeWindowEvent(TradeWindowEvent.TRADE_INVITE);
               _loc2_.charId = this._selectedChar.id;
               EventManager.dispatchEvent(_loc2_);
               break;
            case CN.TROOP_MENU_STALL:
               API.ui.viewStall(this._selectedChar.id);
               break;
            case CN.ZENGHUA:
               MarryTableManager.getInstance().openMarryZengHuaWindow(this._selectedChar.id,this._selectedChar.name,this._selectedChar.face,this._selectedChar.level);
         }
      }
      
      public function removeSingleData(param1:int) : void
      {
         this.removeCell(param1);
         this.setPackStatus();
      }
      
      private function __expend(param1:MouseEvent) : void
      {
         this.expendBtn.selected = !this.expendBtn.selected;
         this.listContainer.visible = this.expendBtn.selected;
         if(this.listContainer.visible)
         {
            this.height = this.listContainer.y + this.listContainer.height;
         }
         else
         {
            this.height = this.titleBar.height;
         }
      }
      
      override public function get width() : Number
      {
         return this.titleBar.width;
      }
   }
}

