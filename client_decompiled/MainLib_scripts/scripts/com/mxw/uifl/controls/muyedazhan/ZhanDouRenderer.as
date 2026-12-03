package com.mxw.uifl.controls.muyedazhan
{
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import fl.controls.listClasses.ICellRenderer;
   import fl.controls.listClasses.ListData;
   import flash.display.Sprite;
   
   public class ZhanDouRenderer extends Sprite implements ICellRenderer
   {
      
      protected var _height:Number;
      
      protected var _width:Number;
      
      protected var _data:Object;
      
      protected var _listData:ListData;
      
      protected var _selected:Boolean;
      
      public function ZhanDouRenderer(param1:int, param2:int)
      {
         super();
         this._width = param1;
         this._height = param2;
         this.createUI();
      }
      
      public function setSize(param1:Number, param2:Number) : void
      {
      }
      
      private function createUI() : void
      {
         var _loc1_:Sprite = new UISwfMovieClipAgent("UISwf_MuYeBattle_zdhLine",true).mcIgnoreLoading;
         _loc1_.y = 20;
         _loc1_.width = this._width;
         addChild(_loc1_);
      }
      
      public function set listData(param1:ListData) : void
      {
         this._listData = param1;
      }
      
      public function get selected() : Boolean
      {
         return this._selected;
      }
      
      public function set data(param1:Object) : void
      {
         if(param1)
         {
            this._data = param1;
         }
      }
      
      public function get listData() : ListData
      {
         return this._listData;
      }
      
      public function get data() : Object
      {
         return this._data;
      }
      
      public function setMouseState(param1:String) : void
      {
      }
      
      public function set selected(param1:Boolean) : void
      {
         if(this._selected != param1)
         {
            this._selected = param1;
         }
      }
   }
}

