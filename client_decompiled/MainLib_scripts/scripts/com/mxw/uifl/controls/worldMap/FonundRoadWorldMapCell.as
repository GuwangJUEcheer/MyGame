package com.mxw.uifl.controls.worldMap
{
   import com.mxw.uifl.base.controls.MLabel;
   import fl.controls.listClasses.ICellRenderer;
   import fl.controls.listClasses.ListData;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   
   public class FonundRoadWorldMapCell extends Sprite implements ICellRenderer
   {
      
      private static const TEXT_COLOR:uint = 16777215;
      
      private var _listData:ListData;
      
      private var _data:Object;
      
      private var _jobLanel:MLabel;
      
      private var _nameLabel:MLabel;
      
      public var background:DisplayObject;
      
      private var _selected:Boolean;
      
      public function FonundRoadWorldMapCell()
      {
         super();
         this.createItem();
      }
      
      public function setSize(param1:Number, param2:Number) : void
      {
      }
      
      public function set listData(param1:ListData) : void
      {
         this._listData = param1;
      }
      
      public function set data(param1:Object) : void
      {
         if(this._data != param1)
         {
            this._data = param1;
            this._nameLabel.text = this._data.name ? this._data.name.toString() : "";
            this._jobLanel.text = this._data.func.toString();
         }
      }
      
      private function overHandler(param1:MouseEvent) : void
      {
         this.background.visible = true;
      }
      
      private function drawSelcetedSkin() : void
      {
      }
      
      private function outHandler(param1:MouseEvent) : void
      {
         if(!this._selected)
         {
            this.background.visible = false;
         }
      }
      
      public function get listData() : ListData
      {
         return this._listData;
      }
      
      private function createItem() : void
      {
         this._nameLabel = new MLabel();
         this._nameLabel.setSize(75,20);
         this._nameLabel.setPosition(5,0);
         this._nameLabel.adjustContent = false;
         addChild(this._nameLabel);
         this._jobLanel = new MLabel();
         this._jobLanel.setSize(90,20);
         this._jobLanel.setPosition(this._nameLabel.x + this._nameLabel.width + 5,0);
         this._jobLanel.adjustContent = false;
         addChild(this._jobLanel);
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.color = TEXT_COLOR;
         _loc1_.size = 12;
         _loc1_.align = TextFormatAlign.LEFT;
         this._nameLabel.textFormat = this._jobLanel.textFormat = _loc1_;
         addEventListener(MouseEvent.ROLL_OUT,this.outHandler,false,0,true);
         addEventListener(MouseEvent.ROLL_OVER,this.overHandler,false,0,true);
         this.background = new MSelected_background1();
         this.background.x = 3;
         this.background.y = -1;
         this.background.width = this._nameLabel.width + this._jobLanel.width + 10;
         this.background.height = height;
         this.addChildAt(this.background,0);
         this.background.visible = false;
         this._nameLabel.showTip = false;
         this._jobLanel.showTip = false;
         this._nameLabel.doubleClickEnabled = true;
         this._jobLanel.doubleClickEnabled = true;
      }
      
      public function setMouseState(param1:String) : void
      {
      }
      
      public function set selected(param1:Boolean) : void
      {
         if(this._selected != param1)
         {
            this._selected = param1;
            this.background.visible = this._selected;
         }
      }
      
      public function get data() : Object
      {
         return this._data;
      }
      
      public function get selected() : Boolean
      {
         return this._selected;
      }
   }
}

