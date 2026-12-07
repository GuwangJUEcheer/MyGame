package com.mxw.uifl.controls.auction
{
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
   
   public class AuctionListItemRenderer extends Sprite implements ICellRenderer
   {
      
      private var _listData:ListData;
      
      private var _data:AuctionLotInfo;
      
      private var _selected:Boolean;
      
      private var _bg:DisplayObject;
      
      private var _nameLabel:MLabel;
      
      private var _sellerLabel:MLabel;
      
      private var _stateLabel:MLabel;
      
      private var _bidLabel:MLabel;
      
      public function AuctionListItemRenderer()
      {
         super();
         this.createChildren();
         addEventListener(MouseEvent.ROLL_OVER,this.overHandler,false,0,true);
         addEventListener(MouseEvent.ROLL_OUT,this.outHandler,false,0,true);
      }
      
      private function createChildren() : void
      {
         this._bg = new MSelected_background1();
         this._bg.width = 248;
         this._bg.height = 42;
         this._bg.visible = false;
         addChild(this._bg);
         this._nameLabel = this.createLabel(110,4,UIConfig.UI_ORANGE);
         this._sellerLabel = this.createLabel(70,118,UIConfig.UI_GREEN);
         this._stateLabel = this.createLabel(60,188,16777215);
         this._bidLabel = this.createLabel(70,4,16773120,22);
      }
      
      private function createLabel(param1:Number, param2:Number, param3:uint, param4:Number = 2) : MLabel
      {
         var _loc5_:MLabel = new MGlowLabel();
         var _loc6_:TextFormat = new TextFormat();
         _loc6_.size = 12;
         _loc6_.color = param3;
         _loc5_.textFormat = _loc6_;
         _loc5_.setSize(param1,18);
         _loc5_.setPosition(param2,param4);
         _loc5_.adjustContent = false;
         _loc5_.showTip = false;
         addChild(_loc5_);
         return _loc5_;
      }
      
      private function overHandler(param1:MouseEvent) : void
      {
         this._bg.visible = true;
      }
      
      private function outHandler(param1:MouseEvent) : void
      {
         if(!this._selected)
         {
            this._bg.visible = false;
         }
      }
      
      public function set data(param1:Object) : void
      {
         this._data = param1 as AuctionLotInfo;
         if(this._data)
         {
            this._nameLabel.text = this._data.itemName;
            this._sellerLabel.text = this._data.sellerName;
            this._stateLabel.text = this._data.getStateText();
            this._bidLabel.text = "当前:" + this._data.displayBid;
         }
      }
      
      public function get data() : Object
      {
         return this._data;
      }
      
      public function set listData(param1:ListData) : void
      {
         this._listData = param1;
      }
      
      public function get listData() : ListData
      {
         return this._listData;
      }
      
      public function set selected(param1:Boolean) : void
      {
         this._selected = param1;
         this._bg.visible = param1;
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
      }
   }
}

