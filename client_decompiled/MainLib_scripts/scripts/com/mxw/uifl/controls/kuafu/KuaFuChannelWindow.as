package com.mxw.uifl.controls.kuafu
{
   import com.mxw.common.API;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.war.WarChannelInfo;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.cell.SelectedChannelCell;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.utils.getTimer;
   
   public class KuaFuChannelWindow extends UIWindow
   {
      
      private static const FENJIEINDEX:int = 27;
      
      private static const MINLEVEL:int = 60;
      
      private static const MAXLEVEL:int = 80;
      
      private var _refreshBtn:MButton3;
      
      private var _lastClickTime:Number = 0;
      
      private var _enterBtn:MButton3;
      
      private var _cells:Array;
      
      private var _currentCell:SelectedChannelCell;
      
      private var _list:Sprite;
      
      public function KuaFuChannelWindow()
      {
         super(595,414,true);
      }
      
      public function setChannel(param1:int) : void
      {
         var _loc4_:SelectedChannelCell = null;
         var _loc2_:int = this._cells ? int(this._cells.length) : 0;
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = this._cells[_loc3_];
            if(Boolean(_loc4_.channelData) && _loc4_.channelData is WarChannelInfo)
            {
               if(_loc4_.channelData.channel_id == param1)
               {
                  this.selectedChannel(_loc4_);
                  break;
               }
            }
            _loc3_++;
         }
      }
      
      private function newView() : void
      {
         var _loc4_:int = 0;
         this.setSize(595,451);
         this._enterBtn.y = _height - this._enterBtn.height - UIConfig.BORDER_GAP;
         this._refreshBtn.y = this._enterBtn.y;
         var _loc1_:MGlowLabel = new MGlowLabel();
         _loc1_.width = 200;
         _loc1_.x = _contentBg.x + 10;
         _loc1_.y = _contentBg.y + 5;
         _loc1_.color = UIConfig.UI_GREEN;
         _loc1_.text = LangUtil.get("KUAFU_CHANNEL_NAME");
         addChild(_loc1_);
         var _loc2_:uint = 0;
         while(_loc2_ < this._cells.length)
         {
            _loc4_ = SelectedChannelCell(this._cells[_loc2_]).channleIndex;
            if(_loc4_ > FENJIEINDEX)
            {
               this._cells[_loc2_].y += 37;
            }
            else
            {
               this._cells[_loc2_].y += 17;
            }
            _loc2_++;
         }
         var _loc3_:MGlowLabel = new MGlowLabel();
         _loc3_.width = 200;
         _loc3_.x = _contentBg.x + 10;
         _loc3_.y = this._cells[FENJIEINDEX].y + this._cells[FENJIEINDEX].height;
         _loc3_.color = UIConfig.UI_GREEN;
         _loc3_.text = LangUtil.get("KUAFU_CHANNEL_LEVEL");
         addChild(_loc3_);
      }
      
      private function selectedChannel(param1:SelectedChannelCell) : void
      {
         if(!this._currentCell || this._currentCell != param1)
         {
            if(this._currentCell)
            {
               this._currentCell.selected = false;
            }
            this._currentCell = param1;
            this._currentCell.selected = true;
         }
      }
      
      private function enterBattleHandler(param1:MouseEvent) : void
      {
         if(!this.isCheckLevel())
         {
            API.ui.addNotice(LangUtil.get("KUAFU_CHANNEL_LEVEL_TISHI"));
            return;
         }
         if(this._currentCell)
         {
            API.client.requestWarPanel_selectWarServer(this._currentCell.channelData.channel_id);
            KuaFuManager.getInstance().battleChannel = (this._currentCell.channelData as WarChannelInfo).channel_id;
            onCloseBtnClick(null);
         }
         else
         {
            API.ui.addNotice(LangUtil.get("KUAFUSERVERLIST_SELECTED_CHANEL_PROMPT"));
         }
      }
      
      public function setData(param1:Array, param2:int) : void
      {
         var _loc5_:WarChannelInfo = null;
         var _loc6_:SelectedChannelCell = null;
         if(this._list.numChildren == 0)
         {
            this.createChannels();
         }
         var _loc3_:int = this._cells ? int(this._cells.length) : 0;
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            this._cells[_loc4_].kuaFuData = _loc4_ + 1;
            this._cells[_loc4_].width = 180;
            _loc4_++;
         }
         _loc3_ = param1 ? int(param1.length) : 0;
         _loc4_ = 0;
         while(_loc4_ < _loc3_)
         {
            _loc5_ = param1[_loc4_];
            _loc5_.maxLoad = param2;
            _loc6_ = this._cells[_loc5_.channel_id - 1];
            _loc6_.kuaFuData = _loc5_;
            _loc6_.width = 180;
            _loc4_++;
         }
         if(Boolean(this._currentCell) && this._currentCell.channelData is int)
         {
            this._currentCell.selected = false;
            this._currentCell = null;
         }
      }
      
      private function selectedCellHandler(param1:MouseEvent) : void
      {
         this.selectedChannel(param1.currentTarget as SelectedChannelCell);
      }
      
      private function createChannels() : void
      {
         var _loc4_:int = 0;
         var _loc5_:SelectedChannelCell = null;
         var _loc1_:Number = 0;
         var _loc2_:Number = 0;
         this._cells = new Array();
         var _loc3_:int = 0;
         while(_loc3_ < 11)
         {
            _loc4_ = 0;
            while(_loc4_ < 3)
            {
               _loc5_ = new ChannelButtonF();
               _loc5_.isScale9Grid = true;
               _loc5_.width = 180;
               _loc5_.y = _loc2_;
               _loc5_.x = _loc1_;
               _loc5_.channleIndex = _loc3_ * 3 + _loc4_ + 1;
               _loc5_.doubleClickEnabled = true;
               _loc5_.enabled = false;
               _loc5_.addEventListener(MouseEvent.CLICK,this.selectedCellHandler);
               _loc5_.addEventListener(MouseEvent.DOUBLE_CLICK,this.doubleClickCellHandler);
               this._list.addChild(_loc5_);
               this._cells.push(_loc5_);
               _loc1_ += _loc5_.width + 10;
               if(_loc5_.channleIndex == 32)
               {
                  break;
               }
               _loc4_++;
            }
            _loc2_ += 30;
            _loc1_ = 0;
            _loc3_++;
         }
         this.newView();
      }
      
      override public function initWindow() : void
      {
         super.initWindow();
         this.setData(KuaFuManager.getInstance().serverList,KuaFuManager.getInstance().maxLoad);
         if(KuaFuManager.getInstance().battleChannel != -1)
         {
            this.setChannel(KuaFuManager.getInstance().battleChannel);
         }
      }
      
      private function doubleClickCellHandler(param1:MouseEvent) : void
      {
         this.selectedChannel(param1.currentTarget as SelectedChannelCell);
         this.enterBattleHandler(null);
      }
      
      private function isCheckLevel() : Boolean
      {
         if(this._currentCell.channleIndex > FENJIEINDEX)
         {
            if(API.dataCenter.stats.level >= MINLEVEL && API.dataCenter.stats.level <= MAXLEVEL)
            {
               return true;
            }
            return false;
         }
         return true;
      }
      
      private function refreshHandler(param1:MouseEvent) : void
      {
         var _loc2_:Number = getTimer();
         if((_loc2_ - this._lastClickTime) / 1000 >= 20)
         {
            this._lastClickTime = _loc2_;
            API.client.requestWarPanel_warServerList();
         }
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         title = LangUtil.get("KUAFU_CHANNEL_TITLE");
         this._list = new Sprite();
         addChild(this._list);
         this._list.x = _contentBg.x + 10;
         this._list.y = _contentBg.y + 10;
         this._enterBtn = BaseUtil.getButton(LangUtil.get("KUAFU_JINRUKUAFUZHANCHANG"));
         this._enterBtn.isScale9Grid = false;
         this._enterBtn.width = UIConfig.btn_width_six;
         this._enterBtn.x = (_width - this._enterBtn.width) / 2;
         this._enterBtn.y = _height - this._enterBtn.height - UIConfig.BORDER_GAP;
         addChild(this._enterBtn);
         this._enterBtn.addEventListener(MouseEvent.CLICK,this.enterBattleHandler);
         this._refreshBtn = BaseUtil.getButton(LangUtil.get("DEFFOR_DESINATION_REFURBISH"));
         this._refreshBtn.isScale9Grid = false;
         this._refreshBtn.width = UIConfig.btn_width_two;
         this._refreshBtn.x = _width - this._refreshBtn.width - UIConfig.CONTENT_GAP;
         this._refreshBtn.y = this._enterBtn.y;
         addChild(this._refreshBtn);
         this._refreshBtn.addEventListener(MouseEvent.CLICK,this.refreshHandler);
      }
   }
}

