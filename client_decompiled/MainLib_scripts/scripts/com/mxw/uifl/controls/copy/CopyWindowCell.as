package com.mxw.uifl.controls.copy
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.utils.BaseUtil;
   import fl.controls.listClasses.ICellRenderer;
   import fl.controls.listClasses.ListData;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   
   public class CopyWindowCell extends Sprite implements ICellRenderer
   {
      
      private var _selected:Boolean;
      
      private var _listData:ListData;
      
      private var _data:*;
      
      private var maxCount:int;
      
      public var backBg:Sprite;
      
      private var copyLevel:TextField;
      
      public var selectedMc:Sprite;
      
      public var selectedFrame:Sprite;
      
      private var copyTroop:TextField;
      
      private var copyName:TextField;
      
      private var copyCount:TextField;
      
      public function CopyWindowCell()
      {
         super();
         this.init();
      }
      
      public function setSize(param1:Number, param2:Number) : void
      {
      }
      
      private function __onMouseOut(param1:MouseEvent) : void
      {
         removeEventListener(MouseEvent.MOUSE_OUT,this.__onMouseOut);
         this.selectedFrame.visible = false;
      }
      
      private function init() : void
      {
         this.backBg = new MSelected_background1();
         this.backBg.width = 298;
         this.backBg.height = 20;
         this.backBg.alpha = 0;
         addChild(this.backBg);
         this.copyName = new TextField();
         this.copyName.mouseEnabled = false;
         this.copyName.text = CN.COPY_CELL_NAME;
         this.copyName.autoSize = TextFieldAutoSize.CENTER;
         this.setTextFieldXYWH(this.copyName,0,0,124,18,UIConfig.UI_BLUE);
         this.copyLevel = new TextField();
         this.copyLevel.mouseEnabled = false;
         this.copyLevel.text = CN.COPY_CELL_LEVEL;
         this.copyLevel.autoSize = TextFieldAutoSize.CENTER;
         this.setTextFieldXYWH(this.copyLevel,132,0,42,18,UIConfig.UI_WHITE);
         this.copyTroop = new TextField();
         this.copyTroop.mouseEnabled = false;
         this.copyTroop.text = CN.COPY_CELL_TROOP;
         this.copyTroop.autoSize = TextFieldAutoSize.CENTER;
         this.setTextFieldXYWH(this.copyTroop,177,0,60,18,UIConfig.UI_WHITE);
         this.copyCount = new TextField();
         this.copyCount.mouseEnabled = false;
         this.copyCount.text = CN.COPY_CELL_COUNT;
         this.copyCount.autoSize = TextFieldAutoSize.CENTER;
         this.setTextFieldXYWH(this.copyCount,232,0,63,18,UIConfig.UI_GREEN);
         this.selectedFrame = new MSelected_background1();
         this.selectedFrame.width = 298;
         this.selectedFrame.height = 20;
         this.selectedFrame.visible = false;
         addEventListener(MouseEvent.MOUSE_OVER,this.__onMouseOver,false,0,true);
         addChild(this.selectedFrame);
         this.selectedMc = new MSelected_background1();
         this.selectedMc.width = 298;
         this.selectedMc.height = 20;
         this.selectedMc.visible = false;
         addChild(this.selectedMc);
      }
      
      public function set data(param1:Object) : void
      {
         var _loc2_:String = null;
         var _loc3_:String = null;
         var _loc4_:String = null;
         this.destroy();
         if(param1)
         {
            _loc2_ = "";
            _loc3_ = "";
            if(param1.hasOwnProperty("data"))
            {
               if(param1.data)
               {
                  this.copyName.htmlText = param1.data.name;
                  this.copyLevel.htmlText = param1.data.reqLevel;
                  _loc3_ = param1.data.teamType;
                  if(Boolean(param1.data.enter.hasOwnProperty("through")) && param1.data.enter.through > 0)
                  {
                     this.maxCount = param1.data.enter.through;
                  }
                  else
                  {
                     this.maxCount = param1.totalCount;
                  }
               }
            }
            else
            {
               this.copyName.htmlText = param1.name;
               this.copyLevel.htmlText = param1.reqLevel;
               _loc3_ = param1.teamType;
               if(Boolean(param1.enter.hasOwnProperty("through")) && param1.enter.through > 0)
               {
                  this.maxCount = param1.enter.through;
               }
               else
               {
                  this.maxCount = param1.totalCount;
               }
            }
            switch(_loc3_)
            {
               case "1":
                  _loc2_ = CN.COPY_CELL_SINGLE;
                  break;
               case "2":
                  _loc2_ = CN.COPY_CELL_TEAM;
                  break;
               case "3":
                  _loc2_ = CN.COPY_CELL_TROOP;
            }
            this.copyTroop.htmlText = _loc2_;
            _loc4_ = "0";
            if(param1.hasOwnProperty("curCount"))
            {
               _loc4_ = param1.curCount;
            }
            this.copyCount.htmlText = CN.replaceString(CN.COPY_CELL_COUNT,_loc4_,this.maxCount);
         }
      }
      
      public function set listData(param1:ListData) : void
      {
         this._listData = param1;
      }
      
      private function __onMouseOver(param1:MouseEvent) : void
      {
         addEventListener(MouseEvent.MOUSE_OUT,this.__onMouseOut,false,0,true);
         this.selectedFrame.visible = true;
      }
      
      public function destroy() : void
      {
         this.copyName.text = "";
         this.copyLevel.text = "";
         this.copyTroop.text = "";
         this.copyCount.text = "";
      }
      
      public function get listData() : ListData
      {
         return this._listData;
      }
      
      public function getCellData() : *
      {
         return this.data;
      }
      
      public function get data() : Object
      {
         return this._data;
      }
      
      private function setTextFieldXYWH(param1:TextField, param2:int, param3:int, param4:int, param5:int, param6:uint = 2003199) : void
      {
         param1.x = param2;
         param1.y = param3;
         param1.width = param4;
         param1.height = param5;
         param1.textColor = param6;
         param1.filters = BaseUtil.getGlowFilter();
         addChild(param1);
      }
      
      public function setMouseState(param1:String) : void
      {
      }
      
      public function set selected(param1:Boolean) : void
      {
         this._selected = param1;
         this.selectedMc.visible = param1;
      }
      
      public function get selected() : Boolean
      {
         return this._selected;
      }
   }
}

