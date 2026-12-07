package com.mxw.uifl.controls.mentoring
{
   import com.mxw.common.tools.JobTool;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.utils.BaseUtil;
   import fl.controls.listClasses.ICellRenderer;
   import fl.controls.listClasses.ListData;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextFormatAlign;
   
   public class PrenticeOrTeacherListRenderer extends Sprite implements ICellRenderer
   {
      
      private var _level:MLabel;
      
      private var _data:Object;
      
      private var _listData:ListData;
      
      private var _selectedBg:Sprite;
      
      private var _name:MLabel;
      
      private var _selected:Boolean;
      
      private var _job:MLabel;
      
      public function PrenticeOrTeacherListRenderer()
      {
         super();
         this.init();
         this.dolayout();
      }
      
      public function setSize(param1:Number, param2:Number) : void
      {
      }
      
      private function newMLabel(param1:String, param2:uint = 2003199) : MLabel
      {
         var _loc3_:MLabel = BaseUtil.getLabel(param1,param2);
         _loc3_.adjustContent = false;
         _loc3_.align = TextFormatAlign.CENTER;
         addChild(_loc3_);
         return _loc3_;
      }
      
      private function init() : void
      {
         this._selectedBg = new MSelected_background1();
         this._selectedBg.width = 285;
         this._selectedBg.height = 23;
         this._selectedBg.x = 2;
         this._selectedBg.y = 0;
         this._selectedBg.visible = false;
         addChild(this._selectedBg);
         this._name = this.newMLabel("");
         this._level = this.newMLabel("");
         this._job = this.newMLabel("");
         addEventListener(MouseEvent.ROLL_OUT,this.outHandler,false,0,true);
         addEventListener(MouseEvent.ROLL_OVER,this.overHandler,false,0,true);
      }
      
      private function overHandler(param1:MouseEvent) : void
      {
         this._selectedBg.visible = true;
      }
      
      public function set listData(param1:ListData) : void
      {
         this._listData = param1;
      }
      
      public function get selected() : Boolean
      {
         return this._selected;
      }
      
      private function outHandler(param1:MouseEvent) : void
      {
         if(!this._selected)
         {
            this._selectedBg.visible = false;
         }
      }
      
      public function set data(param1:Object) : void
      {
         this._data = param1;
         if(param1)
         {
            this._name.htmlText = param1.name;
            this._level.htmlText = param1.level + "";
            this._job.htmlText = JobTool.getJobString(this._data.job);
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
      
      private function dolayout() : void
      {
         this._name.x = 0;
         this._name.y = 0;
         this._name.width = 144;
         this._name.height = 20;
         this._level.x = this._name.x + this._name.width;
         this._level.y = this._name.y;
         this._level.width = 71;
         this._level.height = this._name.height;
         this._job.x = this._level.x + this._level.width;
         this._job.y = this._name.y;
         this._job.width = 71;
         this._job.height = this._name.height;
      }
      
      public function set selected(param1:Boolean) : void
      {
         if(this._selected != param1)
         {
            this._selected = param1;
            this._selectedBg.visible = this._selected;
         }
      }
   }
}

