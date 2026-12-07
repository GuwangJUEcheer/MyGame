package com.mxw.uifl.controls.activity
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.ImgType;
   import com.mxw.uifl.base.controls.MCheckBox;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.utils.BaseUtil;
   import fl.containers.ScrollPane;
   import fl.controls.ScrollPolicy;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   
   public class ActivityPane extends Sprite
   {
      
      private var instructionScrollPane:ScrollPane;
      
      private var background2:Sprite;
      
      private var _height:int;
      
      private var _width:int;
      
      private var checkbox:MCheckBox;
      
      private var listContainer:Sprite;
      
      private var listScrollPane:ScrollPane;
      
      private var background1:Sprite;
      
      private var selectedCell:ActivityPaneCell;
      
      private var tempData:Array = [];
      
      private var instructionText:TextField;
      
      private var _sortedData:Array;
      
      private var _baseData:Array;
      
      public function ActivityPane(param1:int, param2:int)
      {
         super();
         this._width = param1;
         this._height = param2;
         this.createUI(param1,param2);
         this.initData();
      }
      
      private function changeComboBox(param1:Event) : void
      {
         this.filterData();
      }
      
      private function createBottomContainer() : void
      {
         this.checkbox = new MCheckBoxF();
         this.checkbox.setAllStatsColor(16777215,16777215,16777215,16777215);
         this.checkbox.text = CN.ACTIVITY_CHECKBOX_TEXT;
         this.checkbox.y = this._height - 20;
         this.checkbox.addEventListener(MouseEvent.CLICK,this.__showFitMyLevelData,false,0,true);
         addChild(this.checkbox);
      }
      
      private function createUI(param1:int, param2:int) : void
      {
         this.background1 = new MPane_background();
         this.background1.width = param1;
         this.background1.height = param2 - 106;
         addChild(this.background1);
         this.background2 = new MPane_background();
         this.background2.width = param1;
         this.background2.height = 80;
         this.background2.y = this.background1.height + 1;
         addChild(this.background2);
         var _loc3_:Sprite = this.createListHeader();
         _loc3_.y = 5;
         this.background1.addChild(_loc3_);
         this.listContainer = new Sprite();
         this.listScrollPane = new ScrollPane();
         this.listScrollPane.width = this.background1.width - 10;
         this.listScrollPane.height = this.background1.height - 30;
         this.listScrollPane.x = 5;
         this.listScrollPane.y = 28;
         this.listScrollPane.source = this.listContainer;
         this.background1.addChild(this.listScrollPane);
         var _loc4_:TextFormat = new TextFormat();
         _loc4_.leading = 4;
         this.instructionText = new TextField();
         this.instructionText.setTextFormat(_loc4_);
         this.instructionText.defaultTextFormat = _loc4_;
         this.instructionText.selectable = false;
         this.instructionText.mouseWheelEnabled = false;
         this.instructionText.multiline = true;
         this.instructionText.wordWrap = true;
         this.instructionText.autoSize = TextFieldAutoSize.LEFT;
         this.instructionText.textColor = 16777215;
         this.instructionText.filters = BaseUtil.getGlowFilter();
         this.instructionText.width = param1 - 30;
         this.instructionScrollPane = new ScrollPane();
         this.instructionScrollPane.width = param1 - 10;
         this.instructionScrollPane.height = 70;
         this.instructionScrollPane.x = this.instructionScrollPane.y = 5;
         this.instructionScrollPane.source = this.instructionText;
         this.instructionScrollPane.horizontalScrollPolicy = ScrollPolicy.OFF;
         this.background2.addChild(this.instructionScrollPane);
         this.createBottomContainer();
      }
      
      private function filterData() : void
      {
         var _loc1_:Object = null;
         this.tempData = [];
         for each(_loc1_ in this._sortedData)
         {
            if(_loc1_.isFuBen == 0)
            {
               this.filterReqLevelData(_loc1_);
            }
         }
         this.createCells(this.tempData);
      }
      
      private function createCells(param1:Array) : void
      {
         var _loc3_:int = 0;
         var _loc4_:ActivityPaneCell = null;
         BaseUtil.removeAllChild(this.listContainer);
         var _loc2_:int = int(param1.length);
         var _loc5_:int = 0;
         while(_loc5_ < _loc2_)
         {
            _loc4_ = new ActivityPaneCell();
            _loc4_.y = _loc3_;
            _loc4_.setData(param1[_loc5_]);
            _loc4_.addEventListener(MouseEvent.CLICK,this.__showInstruction,false,0,true);
            this.listContainer.addChild(_loc4_);
            _loc3_ += _loc4_.height + 1;
            _loc5_++;
         }
         this.listContainer.graphics.beginFill(0,0);
         this.listContainer.graphics.drawRect(0,0,this.listScrollPane.width - 25,_loc3_);
         this.listContainer.graphics.endFill();
         this.listScrollPane.update();
      }
      
      private function initData() : void
      {
         this._baseData = [];
         var _loc1_:Object = ImgUtil.getImg(ImgType.Etc,"HuoDongAndFuBen");
         var _loc2_:int = 0;
         while(_loc2_ < 1000)
         {
            if(!_loc1_.hasOwnProperty(_loc2_ + ""))
            {
               break;
            }
            this._baseData.push(_loc1_[_loc2_]);
            _loc2_++;
         }
      }
      
      private function createListHeader() : Sprite
      {
         var _loc2_:int = 0;
         var _loc3_:MLabel = null;
         var _loc4_:Sprite = null;
         var _loc1_:Sprite = new Sprite();
         var _loc5_:int = int(CN.ACTIVITY_COPY_LIST_HEADER.length);
         var _loc6_:int = 0;
         while(_loc6_ < _loc5_)
         {
            _loc3_ = this.createTF(CN.ACTIVITY_COPY_LIST_HEADER[_loc6_].width,CN.ACTIVITY_COPY_LIST_HEADER[_loc6_].title);
            _loc3_.x = _loc2_;
            _loc1_.addChild(_loc3_);
            _loc2_ += _loc3_.width;
            if(_loc6_ < _loc5_ - 1)
            {
               _loc4_ = new TableSeparatorLineF();
               _loc4_.x = _loc2_ - 1;
               _loc4_.y = -1;
               _loc1_.addChild(_loc4_);
            }
            _loc6_++;
         }
         var _loc7_:Sprite = new LineHPicF();
         _loc7_.width = this._width - 10;
         _loc7_.x = 5;
         _loc7_.y = 20;
         _loc1_.addChild(_loc7_);
         _loc1_.graphics.beginFill(0,0);
         _loc1_.graphics.drawRect(0,0,this._width,22);
         _loc1_.graphics.endFill();
         return _loc1_;
      }
      
      public function setData(param1:Array) : void
      {
         var _loc6_:int = 0;
         var _loc8_:Object = null;
         var _loc9_:String = null;
         this._sortedData = [];
         var _loc2_:Array = [];
         var _loc3_:Array = [];
         param1.sortOn("index",Array.NUMERIC);
         var _loc4_:int = 0;
         var _loc5_:int = int(param1.length);
         _loc6_ = 0;
         while(_loc6_ < _loc5_)
         {
            if(Boolean(param1[_loc6_]) && _loc6_ == param1[_loc6_].index)
            {
               _loc9_ = param1[_loc6_].value == -1 ? "" : param1[_loc6_].value + "/";
               if(param1[_loc6_].max < 1)
               {
                  this._baseData[_loc6_].meiriCount = this._baseData[_loc6_].meiri;
               }
               else
               {
                  this._baseData[_loc6_].meiriCount = _loc9_ + param1[_loc6_].max + this._baseData[_loc6_].meiri;
               }
            }
            if(!param1[_loc6_].fuben)
            {
               _loc4_++;
            }
            _loc6_++;
         }
         var _loc7_:int = 0;
         for each(_loc8_ in this._baseData)
         {
            if(Object(_loc8_).hasOwnProperty("isFuBen") && _loc8_.isFuBen == 0 && (Object(_loc8_).hasOwnProperty("isWeekly") && _loc8_.isWeekly == 0 || !Object(_loc8_).hasOwnProperty("isWeekly")))
            {
               if(_loc7_ >= _loc4_)
               {
                  return;
               }
               _loc2_.push(_loc8_);
               _loc7_++;
            }
         }
         this.tempData = _loc2_;
         this._sortedData = _loc2_;
         this.createCells(_loc2_);
      }
      
      private function __showFitMyLevelData(param1:MouseEvent) : void
      {
         this.filterData();
      }
      
      private function filterReqLevelData(param1:Object) : void
      {
         if(this.checkbox.selected && param1.reqLevel <= API.dataCenter.stats.level)
         {
            this.tempData.push(param1);
         }
         else if(!this.checkbox.selected)
         {
            this.tempData.push(param1);
         }
      }
      
      private function __showInstruction(param1:MouseEvent) : void
      {
         if(this.selectedCell)
         {
            this.selectedCell.selected = false;
         }
         this.selectedCell = param1.currentTarget as ActivityPaneCell;
         this.selectedCell.selected = true;
         var _loc2_:String = BaseUtil.formatStr(param1.currentTarget.data.desc);
         this.instructionText.htmlText = _loc2_;
         this.instructionScrollPane.update();
      }
      
      private function createTF(param1:int, param2:String) : MLabel
      {
         var _loc3_:TextFormat = new TextFormat();
         _loc3_.align = TextFormatAlign.CENTER;
         var _loc4_:MLabel = BaseUtil.getLabel(param2,16777215);
         _loc4_.adjustContent = false;
         _loc4_.textField.setTextFormat(_loc3_);
         _loc4_.textField.defaultTextFormat = _loc3_;
         _loc4_.width = param1;
         return _loc4_;
      }
   }
}

