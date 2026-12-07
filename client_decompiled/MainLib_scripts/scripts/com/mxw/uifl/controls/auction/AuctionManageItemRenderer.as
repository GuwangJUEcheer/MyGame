package com.mxw.uifl.controls.auction
{
   import com.mxw.common.API;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.auction.AuctionLotInfo;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import fl.controls.listClasses.ICellRenderer;
   import fl.controls.listClasses.ListData;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextFormat;
   
   public class AuctionManageItemRenderer extends Sprite implements ICellRenderer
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
      
      private var _stateLabel:MLabel;
      
      private var _actionBtn:MButton3;
      
      private var _width:Number = 320;
      
      private var _height:Number = 50;
      
      public function AuctionManageItemRenderer()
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
         this._itemBg.y = 5;
         this._itemBg.width = 40;
         this._itemBg.height = 40;
         addChild(this._itemBg);
         this._countLabel = this.createLabel(18,0,16777215,"right");
         this._countLabel.width = 18;
         this._countLabel.height = 18;
         this._countLabel.setPosition(this._itemBg.x + 22,this._itemBg.y + 20);
         this._nameLabel = this.createLabel(132,78,UIConfig.UI_ORANGE,"left");
         this._stateLabel = this.createLabel(64,242,UIConfig.UI_WHITE,"center");
         this._actionBtn = new MButtonF();
         this._actionBtn.width = 56;
         this._actionBtn.height = 22;
         this._actionBtn.y = 14;
         this._actionBtn.addEventListener(MouseEvent.CLICK,this.actionHandler,false,0,true);
         addChild(this._actionBtn);
      }
      
      private function createLabel(param1:Number, param2:Number, param3:uint, param4:String) : MLabel
      {
         var _loc5_:MLabel = new MGlowLabel();
         var _loc6_:TextFormat = new TextFormat();
         _loc6_.size = 12;
         _loc6_.color = param3;
         _loc5_.textFormat = _loc6_;
         _loc5_.setSize(param1,18);
         _loc5_.setPosition(param2,16);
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
         this._grid.graphics.moveTo(236,0);
         this._grid.graphics.lineTo(236,_loc2_);
         this._grid.graphics.moveTo(_loc1_ - 66,0);
         this._grid.graphics.lineTo(_loc1_ - 66,_loc2_);
      }
      
      private function getStateLabel(param1:AuctionLotInfo) : String
      {
         if(param1 == null)
         {
            return "";
         }
         return param1.getStateText();
      }
      
      public function set data(param1:Object) : void
      {
         this._data = param1 as AuctionLotInfo;
         if(!this._data)
         {
            this._idxLabel.text = "";
            this._nameLabel.text = "";
            this._stateLabel.text = "";
            this.clearIcon();
            this._countLabel.text = " ";
            this._actionBtn.visible = false;
            return;
         }
         this._idxLabel.text = this._listData ? this._listData.index + 1 : "0";
         this.drawIcon();
         this._countLabel.text = this._data.itemCount > 1 ? this._data.itemCount : " ";
         this._nameLabel.text = this._data.itemName;
         this._stateLabel.text = this.getStateLabel(this._data);
         if(this._data.state == 0 && this._data.sellerId == API.dataCenter.stats.id)
         {
            this._actionBtn.text = "下架";
            this._actionBtn.visible = true;
         }
         else if(this._data.state == 2 && this._data.highestBidderId == API.dataCenter.stats.id)
         {
            this._actionBtn.text = "领取";
            this._actionBtn.visible = true;
         }
         else if(this._data.state == 3 && this._data.sellerId == API.dataCenter.stats.id)
         {
            this._actionBtn.text = "取回";
            this._actionBtn.visible = true;
         }
         else if(this._data.state == 4 && this._data.sellerId == API.dataCenter.stats.id)
         {
            this._actionBtn.text = "取回";
            this._actionBtn.visible = true;
         }
         else
         {
            this._actionBtn.visible = false;
         }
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
      
      private function actionHandler(param1:MouseEvent) : void
      {
         if(!this._data)
         {
            return;
         }
         if(this._data.state == 0 && this._data.sellerId == API.dataCenter.stats.id)
         {
            API.client.requestAuctionCancel(this._data.lotId);
         }
         else if(this._data.state == 2 && this._data.highestBidderId == API.dataCenter.stats.id)
         {
            API.client.requestAuctionClaim(this._data.lotId);
         }
         else if(this._data.state == 3 && this._data.sellerId == API.dataCenter.stats.id)
         {
            API.client.requestAuctionClaim(this._data.lotId);
         }
         else if(this._data.state == 4 && this._data.sellerId == API.dataCenter.stats.id)
         {
            API.client.requestAuctionClaim(this._data.lotId);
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
         this._idxLabel.setPosition(4,16);
         this._idxLabel.setSize(22,18);
         this._itemBg.x = 32;
         this._itemBg.y = 5;
         this._nameLabel.x = 78;
         this._nameLabel.setSize(150,18);
         this._stateLabel.x = 242;
         this._stateLabel.setSize(56,18);
         this._actionBtn.x = this._width - 62;
         this._countLabel.setPosition(this._itemBg.x + 22,this._itemBg.y + 20);
         this.drawIcon();
      }
   }
}

