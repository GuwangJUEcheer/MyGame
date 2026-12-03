package com.mxw.uifl.controls.copy
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.JobTool;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.utils.BaseUtil;
   import fl.controls.listClasses.ICellRenderer;
   import fl.controls.listClasses.ListData;
   import flash.display.Sprite;
   import flash.text.TextFieldAutoSize;
   
   public class RemitCopyWindowCell extends Sprite implements ICellRenderer
   {
      
      private var _level:MLabel;
      
      private var _listData:ListData;
      
      private var _data:*;
      
      private var _state:MLabel;
      
      private var _menpai:MLabel;
      
      private var _name:MLabel;
      
      private var _selected:Boolean;
      
      public function RemitCopyWindowCell()
      {
         super();
         this.init();
      }
      
      public function destroy() : void
      {
         this._name.htmlText = "";
         this._level.htmlText = "";
         this._menpai.htmlText = "";
         this._state.htmlText = "";
      }
      
      public function setSize(param1:Number, param2:Number) : void
      {
      }
      
      private function init() : void
      {
         this._name = BaseUtil.getLabel("",2003199,true);
         this._name.align = TextFieldAutoSize.CENTER;
         this.setTextFieldXYWH(this._name,0,0,105,20);
         this._level = BaseUtil.getLabel("",2003199,true);
         this._level.align = TextFieldAutoSize.CENTER;
         this.setTextFieldXYWH(this._level,106,0,41,20);
         this._menpai = BaseUtil.getLabel("",2003199,true);
         this._menpai.align = TextFieldAutoSize.CENTER;
         this.setTextFieldXYWH(this._menpai,148,0,52,20);
         this._state = BaseUtil.getLabel(CN.REMITCOPYCELL_SET_PAUSE_ON,2003199,true);
         this._state.align = TextFieldAutoSize.CENTER;
         this.setTextFieldXYWH(this._state,200,0,52,20);
      }
      
      public function set listData(param1:ListData) : void
      {
         this._listData = param1;
      }
      
      private function setTextFieldXYWH(param1:MLabel, param2:int, param3:int, param4:int, param5:int) : void
      {
         param1.x = param2;
         param1.y = param3 - 2;
         param1.width = param4;
         param1.height = param5;
         addChild(param1);
      }
      
      public function get selected() : Boolean
      {
         return this._selected;
      }
      
      public function set data(param1:Object) : void
      {
         var _loc2_:String = null;
         var _loc3_:String = null;
         this.destroy();
         if(param1)
         {
            this._data = param1;
            this._name.htmlText = param1.name;
            this._level.htmlText = param1.level;
            _loc2_ = JobTool.getJobName(param1.jobId);
            this._menpai.htmlText = _loc2_;
            _loc3_ = "";
            switch(param1.stat)
            {
               case 0:
                  _loc3_ = CN.REMITCOPYCELL_SET_PAUSE_ON;
                  break;
               case 1:
                  _loc3_ = CN.DIALOG_BTN_ACCEPT;
                  break;
               case 2:
                  _loc3_ = CN.DIALOG_BTN_DECLINE;
                  break;
               case 3:
                  _loc3_ = CN.REMITCOPYCELL_WEI_XIANG_YING;
            }
            this._state.htmlText = _loc3_;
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
         this._selected = param1;
      }
   }
}

