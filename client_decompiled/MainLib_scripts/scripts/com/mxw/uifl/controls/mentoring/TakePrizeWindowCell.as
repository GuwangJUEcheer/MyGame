package com.mxw.uifl.controls.mentoring
{
   import com.mxw.common.API;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.utils.BaseUtil;
   import fl.controls.listClasses.ICellRenderer;
   import fl.controls.listClasses.ListData;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextFormatAlign;
   
   public class TakePrizeWindowCell extends Sprite implements ICellRenderer
   {
      
      private var _level:MLabel;
      
      private var _data:Object;
      
      private var _listData:ListData;
      
      private var _selectedBg:Sprite;
      
      private var takeBtn:MButton3;
      
      private var _shengwang:MLabel;
      
      private var _jingyan:MLabel;
      
      private var _name:MLabel;
      
      private var _selected:Boolean;
      
      public function TakePrizeWindowCell()
      {
         super();
         this.init();
         this.dolayout();
      }
      
      private function newMLabel(param1:String, param2:int, param3:int = 20, param4:uint = 16777215) : MLabel
      {
         var _loc5_:MLabel = BaseUtil.getLabel(param1,param4);
         _loc5_.width = param2;
         _loc5_.height = param3;
         _loc5_.adjustContent = false;
         _loc5_.align = TextFormatAlign.CENTER;
         addChild(_loc5_);
         return _loc5_;
      }
      
      private function init() : void
      {
         this._name = this.newMLabel("",140);
         this._level = this.newMLabel("",54);
         this._jingyan = this.newMLabel("",95);
         this._shengwang = this.newMLabel("",95);
         this._selectedBg = new MSelected_background1();
         this._selectedBg.width = 425;
         this._selectedBg.height = 24;
         this._selectedBg.x = 2;
         this._selectedBg.y = 0;
         this._selectedBg.visible = false;
         addChild(this._selectedBg);
         this.takeBtn = new MButtonF();
         this.takeBtn.isScale9Grid = false;
         this.takeBtn.width = UIConfig.btn_width_two;
         this.takeBtn.text = LangUtil.get("AWARD_BTN");
         this.takeBtn.addEventListener(MouseEvent.CLICK,this.onClickTakeBtn,false,0,true);
         addChild(this.takeBtn);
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
         if(this._data)
         {
            this.takeBtn.enabled = true;
            this._name.text = param1.name;
            this._level.text = param1.level;
            this._jingyan.text = "" + param1.exp;
            this._shengwang.text = "" + param1.fame;
            if(param1.fame == 0 && param1.exp == 0)
            {
               this.takeBtn.enabled = false;
            }
            else
            {
               this.takeBtn.enabled = true;
            }
         }
      }
      
      public function setSize(param1:Number, param2:Number) : void
      {
      }
      
      public function get listData() : ListData
      {
         return this._listData;
      }
      
      private function onClickTakeBtn(param1:MouseEvent) : void
      {
         API.client.Tutor_requestFetchFameExp(this._data.charId);
      }
      
      public function setMouseState(param1:String) : void
      {
      }
      
      private function dolayout() : void
      {
         this._name.x = 0;
         this._name.y = 0;
         this._level.x = this._name.x + this._name.width;
         this._level.y = this._name.y;
         this._jingyan.x = this._level.x + this._level.width;
         this._jingyan.y = this._name.y;
         this._shengwang.x = this._jingyan.x + this._jingyan.width;
         this._shengwang.y = this._name.y;
         this.takeBtn.x = this._shengwang.x + this._shengwang.width + 3;
         this.takeBtn.y = this._name.y;
      }
      
      public function get data() : Object
      {
         return this._data;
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

