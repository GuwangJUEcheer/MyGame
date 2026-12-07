package com.mxw.uifl.controls.auction
{
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.auction.AuctionLotInfo;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import fl.controls.listClasses.ICellRenderer;
   import fl.controls.listClasses.ListData;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextFormat;
   
   public class AuctionPublicItemRenderer extends Sprite implements ICellRenderer
   {
      
      private var _data:AuctionLotInfo;
      
      private var _listData:ListData;
      
      private var _selected:Boolean;
      
      private var _grid:Sprite;
      
      private var _overBg:DisplayObject;
      
      private var _idxLabel:MLabel;
      
      private var _itemBg:Sprite;
      
      private var _itemIcon:DisplayObject;
      
      private var _countLabel:MLabel;
      
      private var _nameLabel:MLabel;
      
      private var _timeLabel:MLabel;
      
      private var _stateLabel:MLabel;
      
      private var _width:Number = 320;
      
      private var _height:Number = 56;
      
      public function AuctionPublicItemRenderer()
      {
         super();
         this.createChildren();
         addEventListener(MouseEvent.ROLL_OVER,this.overHandler,false,0,true);
         addEventListener(MouseEvent.ROLL_OUT,this.outHandler,false,0,true);
      }
      
      private function createChildren() : void
      {
         this._grid = new Sprite();
         addChild(this._grid);
         this._overBg = new MSelected_background1();
         this._overBg.visible = false;
         addChild(this._overBg);
         this._idxLabel = this.createLabel(26,8,16777215,"center");
         this._itemBg = new MGrid_background();
         this._itemBg.x = 32;
         this._itemBg.y = 8;
         this._itemBg.width = 40;
         this._itemBg.height = 40;
         addChild(this._itemBg);
         this._countLabel = this.createLabel(18,0,16777215,"right");
         this._countLabel.width = 18;
         this._countLabel.height = 18;
         this._countLabel.setPosition(this._itemBg.x + 22,this._itemBg.y + 20);
         this._nameLabel = this.createLabel(132,78,UIConfig.UI_ORANGE,"left");
         this._timeLabel = this.createLabel(80,214,UIConfig.UI_WHITE,"center");
         this._stateLabel = this.createLabel(40,296,UIConfig.UI_GREEN,"center");
      }
      
      private function createLabel(param1:Number, param2:Number, param3:uint, param4:String) : MLabel
      {
         var _loc5_:MLabel = new MGlowLabel();
         var _loc6_:TextFormat = new TextFormat();
         _loc6_.size = 12;
         _loc6_.color = param3;
         _loc5_.textFormat = _loc6_;
         _loc5_.setSize(param1,18);
         _loc5_.setPosition(param2,18);
         _loc5_.align = param4;
         _loc5_.adjustContent = false;
         _loc5_.showTip = false;
         addChild(_loc5_);
         return _loc5_;
      }
      
      private function drawGrid() : void
      {
         var _loc1_:Number = this._width;
         var _loc2_:Number = this._height;
         this._grid.graphics.clear();
         this._grid.graphics.lineStyle(1,9133611,1);
         this._grid.graphics.beginFill(5913364,0.22);
         this._grid.graphics.drawRect(0,0,_loc1_,_loc2_ - 1);
         this._grid.graphics.endFill();
         this._grid.graphics.moveTo(30,0);
         this._grid.graphics.lineTo(30,_loc2_);
         this._grid.graphics.moveTo(74,0);
         this._grid.graphics.lineTo(74,_loc2_);
         this._grid.graphics.moveTo(214,0);
         this._grid.graphics.lineTo(214,_loc2_);
         this._grid.graphics.moveTo(296,0);
         this._grid.graphics.lineTo(296,_loc2_);
      }
      
      private function formatRemain(param1:int) : String
      {
         if(param1 <= 0)
         {
            return "开拍";
         }
         if(param1 < 60)
         {
            return param1 + "秒后";
         }
         return int(param1 / 60) + "分后";
      }
      
      private function getRemainSeconds(param1:AuctionLotInfo) : int
      {
         var _loc2_:int = AuctionDataManager.getInstance().getCurrentServerTime();
         if(param1.state == 0)
         {
            return Math.max(0,param1.previewEndAt - _loc2_);
         }
         if(param1.state == 1)
         {
            return Math.max(0,param1.bidEndAt - _loc2_);
         }
         return 0;
      }
      
      public function set data(param1:Object) : void
      {
         this._data = param1 as AuctionLotInfo;
         if(!this._data)
         {
            this._idxLabel.text = "";
            this._nameLabel.text = "";
            this._timeLabel.text = "";
            this._stateLabel.text = "";
            this.clearIcon();
            this._countLabel.text = " ";
            return;
         }
         this._idxLabel.text = this._listData ? this._listData.index + 1 : "0";
         this.drawIcon();
         this._countLabel.text = this._data.itemCount > 1 ? this._data.itemCount : " ";
         this._nameLabel.text = this._data.itemName;
         this._timeLabel.text = this._data.state == 0 ? this.formatRemain(this.getRemainSeconds(this._data)) : (this._data.state == 1 ? "进行中" : "--");
         this._stateLabel.text = this._data.getStateText();
      }
      
      private function clearIcon() : void
      {
         if(this._itemIcon && this._itemIcon.parent)
         {
            this._itemIcon.parent.removeChild(this._itemIcon);
         }
         this._itemIcon = null;
      }
      
      private function drawIcon() : void
      {
         this.clearIcon();
         if(!this._data || !this._data.itemData)
         {
            return;
         }
         this._itemIcon = PicTool.getItemPic(this._data.itemData.id,PicTool.ICON);
         if(this._itemIcon)
         {
            this._itemIcon.x = this._itemBg.x + Math.round((40 - this._itemIcon.width) / 2);
            this._itemIcon.y = this._itemBg.y + Math.round((40 - this._itemIcon.height) / 2);
            addChild(this._itemIcon);
         }
      }
      
      public function get data() : Object
      {
         return this._data;
      }
      
      public function set listData(param1:ListData) : void
      {
         this._listData = param1;
         if(this._data)
         {
            this._idxLabel.text = this._listData.index + 1;
         }
      }
      
      public function get listData() : ListData
      {
         return this._listData;
      }
      
      public function set selected(param1:Boolean) : void
      {
         this._selected = param1;
         this._overBg.visible = param1;
      }
      
      public function get selected() : Boolean
      {
         return this._selected;
      }
      
      public function setMouseState(param1:String) : void
      {
      }
      
      public function setSize(param1:Number, param2:Number) : void
      {
         this._width = param1;
         this._height = param2;
         this.drawGrid();
         this._overBg.width = param1;
         this._overBg.height = param2;
         this._idxLabel.setSize(22,18);
         this._idxLabel.setPosition(4,18);
         this._itemBg.x = 32;
         this._itemBg.y = 8;
         this._nameLabel.x = 78;
         this._nameLabel.setSize(132,18);
         this._timeLabel.x = 214;
         this._timeLabel.setSize(80,18);
         this._stateLabel.x = 296;
         this._stateLabel.setSize(40,18);
         this._countLabel.setPosition(this._itemBg.x + 22,this._itemBg.y + 20);
         this.drawIcon();
      }
   }
}

