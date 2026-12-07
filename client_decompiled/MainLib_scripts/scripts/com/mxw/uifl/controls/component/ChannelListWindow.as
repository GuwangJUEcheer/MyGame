package com.mxw.uifl.controls.component
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.KeyCode;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.controls.cell.SelectedChannelCell;
   import com.mxw.uifl.controls.familly.ProgressView;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import com.mxw.uifl.events.ChangeChannelFrameEvent;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.KeyboardEvent;
   import flash.events.MouseEvent;
   import flash.utils.getTimer;
   
   public class ChannelListWindow extends UIWindow
   {
      
      private static const CHANEL_CD:Number = 30;
      
      private static const MAX_CHANNEL:int = 8;
      
      private static var lastChangeChannelTime:int = int.MIN_VALUE;
      
      private var _channelData:Array;
      
      private var _currentChannelId:int = -1;
      
      private var _selectedChannelPanel:Sprite;
      
      private var _selectedCell:SelectedChannelCell;
      
      public function ChannelListWindow()
      {
         super(230,284);
         this.init();
         this.addEventListener(Event.ADDED_TO_STAGE,this.onAddStageHand);
      }
      
      public static function create() : ChannelListWindow
      {
         return new ChannelListWindow();
      }
      
      public function setChannel(param1:int, param2:Boolean = true) : void
      {
         var _loc4_:int = 0;
         var _loc5_:SelectedChannelCell = null;
         this._currentChannelId = param1;
         if(param2)
         {
            this.hideProgress();
         }
         var _loc3_:int = this._channelData ? int(this._channelData.length) : 0;
         if(this._selectedChannelPanel.numChildren >= _loc3_)
         {
            _loc4_ = 0;
            while(_loc4_ < _loc3_)
            {
               _loc5_ = this._selectedChannelPanel.getChildAt(_loc4_) as SelectedChannelCell;
               if(_loc5_.channleIndex == this._currentChannelId)
               {
                  this.setSelectedCell(_loc5_);
                  break;
               }
               _loc4_++;
            }
         }
      }
      
      public function updateChannelData(param1:Boolean, param2:int, param3:int) : void
      {
         var _loc4_:SelectedChannelCell = null;
         if(this._selectedChannelPanel.numChildren > param2 - 1 && param2 > 0)
         {
            this._channelData = API.dataCenter.channelList;
            _loc4_ = this._selectedChannelPanel.getChildAt(param2 - 1) as SelectedChannelCell;
            if(param1)
            {
               _loc4_.channelData = {
                  "channelId":param2,
                  "load":param3,
                  "name":_loc4_.channleIndex + LangUtil.get("COMMON_XIAN") + "      "
               };
            }
            else
            {
               _loc4_.channelData = param2;
            }
         }
      }
      
      public function get currentChannelId() : int
      {
         return this._currentChannelId;
      }
      
      private function enterChannel() : void
      {
         if(KuaFuManager.getInstance().isJingJiApply)
         {
            KuaFuManager.getInstance().sureToCancelJingJiApply(this.sureToEnterChannel);
         }
         else
         {
            this.sureToEnterChannel();
         }
      }
      
      private function hideProgress() : void
      {
         ProgressView.hideProgress(this);
         if(parent)
         {
            onCloseBtnClick(null);
         }
      }
      
      private function init() : void
      {
         var _loc3_:SelectedChannelCell = null;
         var _loc1_:Number = 0;
         var _loc2_:int = 0;
         while(_loc2_ < MAX_CHANNEL)
         {
            _loc3_ = new ChannelButtonF();
            this._selectedChannelPanel.addChild(_loc3_);
            _loc3_.y = _loc1_;
            _loc3_.channleIndex = _loc2_ + 1;
            _loc3_.channelData = _loc3_.channleIndex;
            _loc1_ += _loc3_.height + 4;
            _loc3_.addEventListener(MouseEvent.CLICK,this.clickBtnHandler,false,0,true);
            _loc2_++;
         }
      }
      
      override protected function onremoveFromStage(param1:Event) : void
      {
         super.onremoveFromStage(param1);
         if(PopUpMananger.stage)
         {
            PopUpMananger.stage.removeEventListener(KeyboardEvent.KEY_DOWN,this.keyDownHandler);
         }
      }
      
      public function setFocus() : void
      {
         if(PopUpMananger.stage)
         {
            PopUpMananger.stage.addEventListener(KeyboardEvent.KEY_DOWN,this.keyDownHandler);
         }
      }
      
      public function getChannelData(param1:int) : Object
      {
         if(this._selectedChannelPanel.numChildren > param1)
         {
            return SelectedChannelCell(this._selectedChannelPanel.getChildAt(param1)).channelData;
         }
         return null;
      }
      
      override protected function createChildren() : void
      {
         title = CN.CHANNEL_CHANGE;
         this._selectedChannelPanel = new Sprite();
         this._selectedChannelPanel.x = 8;
         this._selectedChannelPanel.y = 38;
         addChild(this._selectedChannelPanel);
      }
      
      private function setSelectedCell(param1:SelectedChannelCell) : void
      {
         if(this._selectedCell)
         {
            this._selectedCell.selected = false;
         }
         this._selectedCell = param1;
         this._selectedCell.selected = true;
      }
      
      public function sureToEnterChannel() : void
      {
         var _loc5_:int = 0;
         if(this._selectedCell.channleIndex == this.currentChannelId)
         {
            API.ui.addNotice(CN.CHANNEL_CHANGE_TIP_SELECT);
            return;
         }
         if(API.map.nowInCopy)
         {
            API.ui.addNotice(CN.CHANNEL_FUBENZHONG);
            return;
         }
         if(API.map.nowInZhanChang)
         {
            API.ui.addNotice(CN.CHANNEL_ZHANCHANGZHONG);
            return;
         }
         var _loc1_:Number = getTimer();
         var _loc2_:Number = Number(API.attackHandler.lastAttackTime);
         var _loc3_:Number = (_loc1_ - _loc2_) / 1000;
         if(_loc3_ < ChannelListWindow.CHANEL_CD)
         {
            _loc5_ = ChannelListWindow.CHANEL_CD - _loc3_;
            _loc5_ = _loc5_ < 1 ? 1 : _loc5_;
            API.ui.addNotice(CN.replaceString(CN.SORRY_LEFTTIME,_loc5_));
            return;
         }
         _loc2_ = lastChangeChannelTime;
         _loc3_ = (_loc1_ - _loc2_) / 1000;
         if(_loc3_ < ChannelListWindow.CHANEL_CD)
         {
            _loc5_ = ChannelListWindow.CHANEL_CD - _loc3_;
            _loc5_ = _loc5_ < 1 ? 1 : _loc5_;
            API.ui.addNotice(CN.replaceString(CN.SORRY_LEFTTIME,_loc5_));
            return;
         }
         if(API.player.player_nowDoubleHealing)
         {
            API.ui.addNotice(CN.SORRY_SHUANGXIU);
            return;
         }
         lastChangeChannelTime = _loc1_;
         var _loc4_:ChangeChannelFrameEvent = new ChangeChannelFrameEvent(ChangeChannelFrameEvent.CHANGE_CHANNEL);
         _loc4_.channelId = this._selectedCell.channelData.channelId as int;
         _loc4_.serverId = this._selectedCell.channelData.serverId as int;
         EventManager.dispatchEvent(_loc4_);
         ProgressView.showProgress(this);
      }
      
      public function hideCloseBtn() : void
      {
         if(closeBtn)
         {
            closeBtn.visible = false;
         }
      }
      
      private function keyDownHandler(param1:KeyboardEvent) : void
      {
         if(!this._channelData)
         {
            return;
         }
         if(!this._selectedCell)
         {
            this._selectedCell = this._selectedChannelPanel.getChildAt(0) as SelectedChannelCell;
         }
         var _loc2_:int = this._selectedCell.channleIndex - 1;
         if(param1.keyCode == KeyCode.KEY_UP)
         {
            if(_loc2_ > 0)
            {
               this.setSelectedCell(this._selectedChannelPanel.getChildAt(_loc2_ - 1) as SelectedChannelCell);
            }
         }
         else if(param1.keyCode == KeyCode.KEY_DOWN)
         {
            if(_loc2_ < this._channelData.length - 1)
            {
               this.setSelectedCell(this._selectedChannelPanel.getChildAt(_loc2_ + 1) as SelectedChannelCell);
            }
         }
         else if(param1.keyCode == KeyCode.KEY_ENTER)
         {
            this.setSelectedCell(this._selectedCell);
            this.enterChannel();
         }
      }
      
      private function onAddStageHand(param1:Event) : void
      {
         this.setFocus();
         ProgressView.hideProgress(this);
         this.setData(API.dataCenter.channelList);
         this.setChannel(API.dataCenter.channelId,false);
      }
      
      public function setData(param1:Array) : void
      {
         var _loc4_:Object = null;
         var _loc5_:SelectedChannelCell = null;
         this._channelData = param1 ? param1 : [];
         var _loc2_:int = int(this._channelData.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = this._channelData[_loc3_];
            if(_loc4_)
            {
               _loc5_ = this._selectedChannelPanel.getChildAt(_loc4_.channelId - 1) as SelectedChannelCell;
               _loc4_.name = _loc5_.channleIndex + LangUtil.get("COMMON_XIAN") + "      ";
               if(_loc4_.channelId == this._currentChannelId)
               {
                  this.setSelectedCell(_loc5_);
               }
               _loc5_.channelData = _loc4_;
            }
            _loc3_++;
         }
      }
      
      private function clickBtnHandler(param1:MouseEvent) : void
      {
         this.setSelectedCell(param1.currentTarget as SelectedChannelCell);
         this.enterChannel();
      }
   }
}

