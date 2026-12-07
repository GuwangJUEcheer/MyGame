package com.mxw.uifl.controls.stall
{
   import com.mxw.common.API;
   import com.mxw.data.stall.StallInfo;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import fl.controls.listClasses.ICellRenderer;
   import fl.controls.listClasses.ListData;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextFormat;
   
   public class StallListItemRenderer extends Sprite implements ICellRenderer
   {
      
      private var _listData:ListData;
      
      private var _data:StallInfo;
      
      private var _background:DisplayObject;
      
      private var _idLabel:MLabel;
      
      private var _petCountLabel:MLabel;
      
      private var _nameLabel:MLabel;
      
      private var _levelLabel:MLabel;
      
      private var _userLabel:MLabel;
      
      private var _itemCountLabel:MLabel;
      
      private var _selected:Boolean;
      
      public function StallListItemRenderer()
      {
         super();
         this.createItem();
         doubleClickEnabled = true;
      }
      
      public function setSize(param1:Number, param2:Number) : void
      {
      }
      
      public function set selected(param1:Boolean) : void
      {
         if(this._selected != param1)
         {
            this._selected = param1;
            this._background.visible = this._selected;
         }
      }
      
      public function set listData(param1:ListData) : void
      {
         this._listData = param1;
         var _loc2_:StallListWindow = API.ui.content.stallListWindow;
         this._idLabel.text = _loc2_.currentPage * _loc2_.pageSize + (this._listData.index + 1) + "";
      }
      
      private function overHandler(param1:MouseEvent) : void
      {
         this._background.visible = true;
      }
      
      private function outHandler(param1:MouseEvent) : void
      {
         if(!this._selected)
         {
            this._background.visible = false;
         }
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
         _loc4_.setPosition(param2,1);
         _loc4_.doubleClickEnabled = true;
         addChild(_loc4_);
         return _loc4_;
      }
      
      public function get selected() : Boolean
      {
         return this._selected;
      }
      
      public function set data(param1:Object) : void
      {
         if(param1)
         {
            this._data = param1 as StallInfo;
            this._userLabel.text = this._data.playerName;
            this._nameLabel.text = this._data.stallName;
            this._levelLabel.text = this._data.playerLevel + "";
            this._itemCountLabel.text = this._data.itemnum + "";
            this._petCountLabel.text = this._data.petnum + "";
         }
      }
      
      public function get listData() : ListData
      {
         return this._listData;
      }
      
      public function setMouseState(param1:String) : void
      {
      }
      
      private function createItem() : void
      {
         addEventListener(MouseEvent.ROLL_OUT,this.outHandler,false,0,true);
         addEventListener(MouseEvent.ROLL_OVER,this.overHandler,false,0,true);
         this._background = new MSelected_background1();
         this._background.y = 0;
         this._background.width = 430;
         this._background.height = 21;
         this.addChildAt(this._background,0);
         this._background.visible = false;
         this._idLabel = this.cretateLabel(50,0);
         this._nameLabel = this.cretateLabel(118,50,65280);
         this._userLabel = this.cretateLabel(93,168,2003199);
         this._levelLabel = this.cretateLabel(50,261);
         this._itemCountLabel = this.cretateLabel(65,311);
         this._petCountLabel = this.cretateLabel(65,376);
      }
      
      public function get data() : Object
      {
         return this._data;
      }
   }
}

