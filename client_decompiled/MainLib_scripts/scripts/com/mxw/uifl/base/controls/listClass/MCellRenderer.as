package com.mxw.uifl.base.controls.listClass
{
   import com.mxw.common.tools.LangUtil;
   import fl.controls.listClasses.ICellRenderer;
   import fl.controls.listClasses.ListData;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   
   public class MCellRenderer extends Sprite implements ICellRenderer
   {
      
      private var _listData:ListData;
      
      private var _data:Object;
      
      public var textField:TextField;
      
      public var background:DisplayObject;
      
      private var _selected:Boolean;
      
      public function MCellRenderer()
      {
         super();
         mouseChildren = false;
         this.textField.selectable = false;
         this.background.visible = false;
         this.background.x = 3;
         this.textField.x = 4;
         this.background.y = 3;
         this.textField.y = 3;
         var _loc1_:TextFormat = this.textField.defaultTextFormat;
         _loc1_.align = TextFormatAlign.LEFT;
         _loc1_.font = LangUtil.get("COMMON_FONT");
         this.textField.setTextFormat(_loc1_);
         this.textField.defaultTextFormat = _loc1_;
         addEventListener(MouseEvent.ROLL_OUT,this.outHandler,false,0,true);
         addEventListener(MouseEvent.ROLL_OVER,this.overHandler,false,0,true);
      }
      
      public function setSize(param1:Number, param2:Number) : void
      {
         this.textField.width = this.background.width = param1 - 6;
         this.background.height = param2 - 4;
      }
      
      public function set listData(param1:ListData) : void
      {
         this._listData = param1;
         this.textField.text = this._listData.label;
      }
      
      private function overHandler(param1:MouseEvent) : void
      {
         this.background.visible = true;
      }
      
      public function get selected() : Boolean
      {
         return this._selected;
      }
      
      public function set data(param1:Object) : void
      {
         this._data = param1;
      }
      
      public function get listData() : ListData
      {
         return this._listData;
      }
      
      public function get data() : Object
      {
         return this._data;
      }
      
      private function outHandler(param1:MouseEvent) : void
      {
         if(!this._selected)
         {
            this.background.visible = false;
         }
      }
      
      public function setMouseState(param1:String) : void
      {
      }
      
      public function set selected(param1:Boolean) : void
      {
         this._selected = param1;
         this.background.visible = this._selected;
      }
   }
}

