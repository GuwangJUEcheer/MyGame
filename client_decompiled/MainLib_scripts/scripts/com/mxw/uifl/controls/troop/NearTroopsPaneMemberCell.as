package com.mxw.uifl.controls.troop
{
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import fl.controls.listClasses.ICellRenderer;
   import fl.controls.listClasses.ListData;
   import flash.display.Sprite;
   
   public class NearTroopsPaneMemberCell extends Sprite implements ICellRenderer
   {
      
      private var _listData:ListData;
      
      protected var _data:Object;
      
      public var memberJobText:MLabel;
      
      public var memberLevelText:MLabel;
      
      private var memberNameLabel:MLabel;
      
      private var _selected:Boolean;
      
      public var line:Sprite;
      
      public function NearTroopsPaneMemberCell()
      {
         super();
         this.memberNameLabel = new MGlowLabel();
         this.memberNameLabel.setSize(80,20);
         this.memberNameLabel.setPosition(5,0);
         this.memberNameLabel.showTip = false;
         this.memberNameLabel.adjustContent = false;
         addChild(this.memberNameLabel);
         this.memberLevelText = new MGlowLabel();
         this.memberLevelText.setSize(40,20);
         this.memberLevelText.setPosition(85,0);
         this.memberLevelText.showTip = false;
         this.memberLevelText.adjustContent = false;
         addChild(this.memberLevelText);
         this.memberJobText = new MGlowLabel();
         this.memberJobText.setSize(65,20);
         this.memberJobText.setPosition(125,0);
         this.memberJobText.showTip = false;
         this.memberJobText.adjustContent = false;
         addChild(this.memberJobText);
      }
      
      public function setSize(param1:Number, param2:Number) : void
      {
      }
      
      public function set selected(param1:Boolean) : void
      {
         this._selected = param1;
      }
      
      public function set data(param1:Object) : void
      {
         this._data = param1;
         this.memberNameLabel.text = param1.name;
         this.memberLevelText.text = param1.level;
         this.memberJobText.text = param1.job;
      }
      
      public function get selected() : Boolean
      {
         return this._selected;
      }
      
      public function set listData(param1:ListData) : void
      {
         this._listData = param1;
      }
      
      public function get listData() : ListData
      {
         return this._listData;
      }
      
      public function get data() : Object
      {
         return this._data;
      }
      
      override public function set y(param1:Number) : void
      {
         super.y = param1;
      }
      
      public function setMouseState(param1:String) : void
      {
      }
      
      override public function set x(param1:Number) : void
      {
         super.x = param1;
      }
   }
}

