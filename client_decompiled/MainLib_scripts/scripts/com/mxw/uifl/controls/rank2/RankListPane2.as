package com.mxw.uifl.controls.rank2
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.paihang.PaiHangInfo;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MPopupMenu;
   import com.mxw.uifl.base.events.MPopupMenuEvent;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.events.ChatEvent;
   import com.mxw.uifl.events.FriendPaneEvent;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextFormat;
   
   public class RankListPane2 extends Sprite
   {
      
      public var renJieBang:Boolean;
      
      private var _listData:Array;
      
      private var rankIdLabel:MLabel;
      
      private var cells:Array;
      
      private var clickCellInfo:PaiHangInfo;
      
      private var rankNumLabel:MLabel;
      
      private var rankNameLabel:MLabel;
      
      private var rankManager:RankWindowManager = RankWindowManager.getInstance();
      
      private var isCharData:Boolean;
      
      private var _popupMenu:MPopupMenu;
      
      private var currCell:RankListCell2;
      
      public function RankListPane2()
      {
         super();
         this.initUI();
      }
      
      public function selectDefaultItem() : void
      {
         if(this.cells)
         {
            this.selectListItem(this.cells[0]);
         }
      }
      
      public function set listData(param1:Array) : void
      {
         this._listData = param1;
         this.requestData();
      }
      
      public function showPopMenu() : void
      {
         this._popupMenu.x = mouseX;
         this._popupMenu.y = mouseY;
         if(this.contains(this._popupMenu) == false)
         {
            addChild(this._popupMenu);
         }
      }
      
      private function __onMouseOverHandler(param1:MouseEvent) : void
      {
         RankListCell2(param1.currentTarget).overVisible = true;
      }
      
      public function requestData(param1:int = 0, param2:int = 10, param3:int = 1) : void
      {
         var _loc4_:Array = null;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         this.removeCellData();
         if(this._listData)
         {
            param2 = param2 >= this._listData.length ? int(this._listData.length) : param2;
            _loc4_ = this._listData.slice(param1,param2);
            _loc5_ = int(_loc4_.length);
            _loc6_ = 0;
            while(_loc6_ < _loc5_)
            {
               _loc7_ = (param3 - 1) * 10 + (_loc6_ + 1);
               RankListCell2(this.cells[_loc6_]).setData(_loc4_[_loc6_],_loc7_);
               this.cells[_loc6_].addEventListener(MouseEvent.CLICK,this.__selectListItem,false,0,true);
               this.cells[_loc6_].addEventListener(MouseEvent.MOUSE_OVER,this.__onMouseOverHandler,false,0,true);
               this.cells[_loc6_].addEventListener(MouseEvent.MOUSE_OUT,this.__onMouseOutHandler,false,0,true);
               _loc6_++;
            }
         }
      }
      
      private function __selectListItem(param1:MouseEvent) : void
      {
         this.rankManager.clickRankList = true;
         this.selectListItem(param1.currentTarget as RankListCell2);
      }
      
      private function cretateLabel(param1:Number, param2:Number, param3:uint = 16777215) : MLabel
      {
         var _loc4_:MLabel = new MGlowLabel();
         _loc4_.adjustContent = false;
         _loc4_.showTip = false;
         var _loc5_:TextFormat = new TextFormat();
         _loc5_.size = 12;
         _loc5_.align = "center";
         _loc5_.color = param3;
         _loc4_.textFormat = _loc5_;
         _loc4_.setSize(param1,20);
         _loc4_.setPosition(param2,0);
         _loc4_.doubleClickEnabled = false;
         addChild(_loc4_);
         return _loc4_;
      }
      
      private function initUI() : void
      {
         var _loc4_:RankListCell2 = null;
         var _loc1_:Number = 0;
         this.rankIdLabel = this.cretateLabel(40,_loc1_);
         this.rankIdLabel.text = CN.RANK_LIST_RANK_NAME;
         _loc1_ += this.rankIdLabel.width;
         this.rankNameLabel = this.cretateLabel(95,_loc1_);
         this.rankNameLabel.text = "--";
         _loc1_ += this.rankNameLabel.width;
         this.rankNumLabel = this.cretateLabel(90,_loc1_);
         this.rankNumLabel.text = "--";
         this.cells = [];
         var _loc2_:Number = 23;
         var _loc3_:uint = 0;
         while(_loc3_ < 10)
         {
            _loc4_ = new RankListCell2();
            _loc4_.y = _loc2_;
            _loc4_.height = 25;
            if(_loc3_ % 2 == 0)
            {
               _loc4_.bgVisible = true;
            }
            addChild(_loc4_);
            _loc2_ += _loc4_.height - 2;
            this.cells.push(_loc4_);
            _loc3_++;
         }
         this._popupMenu = new MPopupMenu([CN.FRIEND_QUERY,CN.FRIEND_PRIVATE,CN.FRIEND_ADD_FRIEND,CN.FRIEND_SHOP],50);
         this._popupMenu.addEventListener(MPopupMenuEvent.UI_MENU_ITEM_CLICK,this.__onMenuHandler,false,0,true);
      }
      
      public function setListTitle(param1:String, param2:String, param3:Boolean = true) : void
      {
         this.isCharData = param3;
         this.rankNameLabel.text = param1;
         this.rankNumLabel.text = param2;
      }
      
      private function __onMenuHandler(param1:MPopupMenuEvent) : void
      {
         var _loc2_:* = undefined;
         var _loc3_:String = null;
         switch(param1.itemText)
         {
            case CN.FRIEND_QUERY:
               if(this.clickCellInfo.charId != API.dataCenter.stats.id)
               {
                  API.ui.clickCharacter(this.clickCellInfo.charId);
               }
               else
               {
                  API.ui.content.setDOShow(UIConfig.CHAR_WINDOW_F,true);
               }
               break;
            case CN.FRIEND_PRIVATE:
               _loc3_ = "";
               _loc2_ = new ChatEvent(ChatEvent.CHECK_ONLINE);
               _loc3_ = this.clickCellInfo.name;
               _loc2_.playName = _loc3_;
               EventManager.dispatchEvent(_loc2_);
               break;
            case CN.FRIEND_ADD_FRIEND:
               if(API.dataCenter.friendListData.isFriend(this.clickCellInfo.charId))
               {
                  API.ui.addNotice(CN.FRIEND_TIP_CHAR_IS_FRIEND_ALREADY);
               }
               else
               {
                  _loc2_ = new FriendPaneEvent(FriendPaneEvent.ADD_FRIEND);
                  _loc2_.groupName = "";
                  _loc2_.friendName = this.clickCellInfo.name;
                  _loc2_.friendId = this.clickCellInfo.charId;
                  EventManager.dispatchEvent(_loc2_);
               }
               break;
            case CN.FRIEND_SHOP:
               API.ui.viewStall(this.clickCellInfo.charId);
         }
      }
      
      private function selectListItem(param1:RankListCell2) : void
      {
         if(this.currCell)
         {
            this.currCell.selected = false;
         }
         this.currCell = param1;
         this.currCell.selected = true;
         this.rankManager.currClickCellInfo = this.clickCellInfo = param1.data as PaiHangInfo;
         if(this.isCharData)
         {
            this.rankManager.clickOneCharList(this.clickCellInfo.charId);
         }
         else
         {
            this.rankManager.clickOnePetList(this.clickCellInfo.charId,this.clickCellInfo.petUid);
         }
         if(this.clickCellInfo.charId != API.dataCenter.stats.id)
         {
            this._popupMenu.resetItem([CN.FRIEND_QUERY,CN.FRIEND_PRIVATE,CN.FRIEND_ADD_FRIEND,CN.FRIEND_SHOP]);
         }
         else
         {
            this._popupMenu.resetItem([CN.FRIEND_QUERY]);
         }
      }
      
      private function __onMouseOutHandler(param1:MouseEvent) : void
      {
         RankListCell2(param1.currentTarget).outVisible = false;
      }
      
      private function removeCellData() : void
      {
         var _loc1_:RankListCell2 = null;
         if(this.currCell)
         {
            this.currCell.selected = false;
            this.currCell = null;
         }
         for each(_loc1_ in this.cells)
         {
            _loc1_.removeData();
            if(_loc1_.hasEventListener(MouseEvent.CLICK))
            {
               _loc1_.removeEventListener(MouseEvent.CLICK,this.__selectListItem);
               _loc1_.removeEventListener(MouseEvent.MOUSE_OVER,this.__onMouseOverHandler);
               _loc1_.removeEventListener(MouseEvent.MOUSE_OUT,this.__onMouseOutHandler);
            }
         }
      }
   }
}

