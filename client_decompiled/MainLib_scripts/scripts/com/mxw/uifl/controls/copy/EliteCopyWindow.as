package com.mxw.uifl.controls.copy
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.pve.HeroEnterItem;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.events.MSpriteEvent;
   import com.mxw.uifl.base.utils.BaseUtil;
   import fl.containers.ScrollPane;
   import fl.controls.ScrollPolicy;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   
   public class EliteCopyWindow extends UIWindow
   {
      
      private var curSelectTabBtn:MButton3;
      
      private var background2:Sprite;
      
      private var background3:Sprite;
      
      private var cellContaier:Sprite;
      
      private var _line:Sprite;
      
      private var scrollPaneCell:ScrollPane;
      
      private var tabBtnArr:Array;
      
      private var cellArr:Array;
      
      private var copyName:TextField;
      
      private var copyDat:Array;
      
      private var data:Array;
      
      private var colCount:int = 4;
      
      private var hgap:int = 10;
      
      private var _mapsArr:Array = [];
      
      private var _maxEnter:int;
      
      public function EliteCopyWindow()
      {
         super(500,426);
         this.init();
      }
      
      private function get mapsArray() : Array
      {
         var _loc6_:Object = null;
         var _loc7_:String = null;
         var _loc8_:int = 0;
         var _loc1_:Array = [];
         if(this.copyDat.length > 0)
         {
            _loc6_ = this.copyDat[this.tabBtnIndex].maps;
            for(_loc7_ in _loc6_)
            {
               _loc1_.push({
                  "copyId":int(_loc7_),
                  "bossId":_loc6_[_loc7_].boss,
                  "mapid":_loc6_[_loc7_].mapid,
                  "count":0,
                  "maxEnter":this._maxEnter
               });
            }
         }
         var _loc2_:Array = this.curEnterCountArrs;
         var _loc3_:int = int(_loc1_.length);
         var _loc4_:int = int(_loc2_.length);
         var _loc5_:int = 0;
         while(_loc5_ < _loc3_)
         {
            _loc8_ = 0;
            while(_loc8_ < _loc4_)
            {
               if(_loc1_[_loc5_].copyId == _loc2_[_loc8_].copyId)
               {
                  _loc1_[_loc5_].count = _loc2_[_loc8_].count;
               }
               _loc8_++;
            }
            _loc5_++;
         }
         return _loc1_.sortOn("copyId");
      }
      
      private function createCell() : void
      {
         var _loc1_:EliteCopyWindowCell = null;
         var _loc5_:Object = null;
         this.removCellContainerChild();
         this.cellArr = [];
         this.colCount = 4;
         var _loc2_:int = 0;
         var _loc3_:int = 5;
         var _loc4_:Object = this.copyDat[this.tabBtnIndex].maps;
         for each(_loc5_ in _loc4_)
         {
            _loc1_ = new EliteCopyWindowCell();
            if(int(_loc2_ % this.colCount) == 0 && _loc2_ > 0 && _loc2_ != 5)
            {
               this._line = new LineHPicF();
               this._line.x = 0;
               this._line.y = _loc3_ + 120 + 8;
               this._line.width = this.scrollPaneCell.width;
               this._line.height = 2;
               this.cellContaier.addChild(this._line);
               _loc3_ = this._line.y + this._line.height + 8;
            }
            if(_loc2_ >= 4)
            {
               if(_loc2_ == 4)
               {
                  _loc1_.x = 84 * (_loc2_ % this.colCount) + this.hgap * (_loc2_ % this.colCount);
                  this.colCount = 5;
               }
               else
               {
                  _loc1_.x = 84 + 84 * (_loc2_ % this.colCount) + this.hgap * (_loc2_ % this.colCount);
               }
            }
            else
            {
               _loc1_.x = 84 + 84 * (_loc2_ % this.colCount) + this.hgap * (_loc2_ % this.colCount);
            }
            _loc1_.y = _loc3_;
            _loc1_.doubleClickEnabled = true;
            _loc1_.addEventListener(MSpriteEvent.MSPRITE_CLICK,this.onClickItem);
            this.cellContaier.addChild(_loc1_);
            this.cellArr.push(_loc1_);
            _loc2_++;
         }
         this.scrollPaneCell.verticalScrollPosition = 0;
         this.scrollPaneCell.update();
      }
      
      public function updateView() : void
      {
         var _loc1_:Object = null;
         var _loc2_:Array = null;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         if(this.data.length > 0)
         {
            for each(_loc1_ in this.data)
            {
               if(this.tabBtnIndex == _loc1_.tabId)
               {
                  _loc2_ = _loc1_.list;
                  _loc3_ = int(_loc2_.length);
                  _loc4_ = int(this.cellArr.length);
                  _loc5_ = 0;
                  while(_loc5_ < _loc3_)
                  {
                     _loc6_ = 0;
                     while(_loc6_ < _loc4_)
                     {
                        if(EliteCopyWindowCell(this.cellArr[_loc6_]).copyId == HeroEnterItem(_loc2_[_loc5_]).copyId)
                        {
                           EliteCopyWindowCell(this.cellArr[_loc6_]).setFilters(HeroEnterItem(_loc2_[_loc5_]).enterCnt < this._maxEnter);
                        }
                        _loc6_++;
                     }
                     _loc5_++;
                  }
               }
            }
         }
      }
      
      private function init() : void
      {
         var _loc1_:TextFormat = null;
         this.data = [];
         this.cellArr = [];
         this.tabBtnArr = [];
         this.copyDat = [];
         this.newBackground();
         _loc1_ = new TextFormat();
         _loc1_.align = TextFormatAlign.CENTER;
         this.copyName = new TextField();
         this.copyName.x = 11;
         this.copyName.width = 84;
         this.copyName.setTextFormat(_loc1_);
         this.copyName.defaultTextFormat = _loc1_;
         this.copyName.wordWrap = this.copyName.multiline = true;
         this.copyName.mouseEnabled = this.copyName.selectable = false;
         this.copyName.filters = BaseUtil.getGlowFilter();
         addChild(this.copyName);
      }
      
      private function removCellContainerChild() : void
      {
         var _loc1_:DisplayObject = null;
         while(this.cellContaier.numChildren > 0)
         {
            _loc1_ = this.cellContaier.getChildAt(0);
            this.cellContaier.removeChild(_loc1_);
            _loc1_ = null;
         }
      }
      
      private function get curEnterCountArrs() : Array
      {
         var _loc2_:Object = null;
         var _loc3_:Array = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc1_:Array = [];
         if(this.data.length > 0)
         {
            for each(_loc2_ in this.data)
            {
               if(this.tabBtnIndex == _loc2_.tabId)
               {
                  _loc3_ = _loc2_.list;
                  _loc4_ = int(_loc3_.length);
                  _loc5_ = 0;
                  while(_loc5_ < _loc4_)
                  {
                     _loc1_.push({
                        "count":HeroEnterItem(_loc3_[_loc5_]).enterCnt,
                        "copyId":HeroEnterItem(_loc3_[_loc5_]).copyId
                     });
                     _loc5_++;
                  }
               }
            }
         }
         return _loc1_;
      }
      
      private function setCellData() : void
      {
         var _loc1_:int = 0;
         this._mapsArr = this.mapsArray;
         var _loc2_:int = 0;
         while(_loc2_ < this._mapsArr.length)
         {
            EliteCopyWindowCell(this.cellArr[_loc2_]).lack = this.copyDat[this.tabBtnIndex].reqLevel <= API.dataCenter.stats.level ? false : true;
            _loc1_ = _loc2_ + 1;
            EliteCopyWindowCell(this.cellArr[_loc2_]).setValue(this._mapsArr[_loc2_],_loc1_,this._mapsArr[_loc2_].copyId);
            _loc2_++;
         }
         this.scrollPaneCell.verticalScrollPosition = 0;
         this.scrollPaneCell.update();
      }
      
      private function getDataToConfig() : void
      {
         this.copyDat = StringTool.getEliteCopyData();
      }
      
      private function onClickItem(param1:MSpriteEvent) : void
      {
         var _loc2_:EliteCopyWindowCell = param1.target as EliteCopyWindowCell;
         this.sureToClickItem(_loc2_);
      }
      
      override public function initWindow() : void
      {
         this.getDataToConfig();
         this.createTabBtn();
         this.setCopyName();
         this.createCell();
         this.setCellData();
         this.updateView();
      }
      
      private function onClickTabBtn(param1:MouseEvent) : void
      {
         if(this.curSelectTabBtn)
         {
            this.curSelectTabBtn.enabled = true;
         }
         this.curSelectTabBtn = param1.target as MButton3;
         this.curSelectTabBtn.enabled = false;
         this.setCopyName();
         this.createCell();
         this.setCellData();
         this.updateView();
      }
      
      private function setCopyName() : void
      {
         this.copyName.htmlText = CN.replaceString(LangUtil.get("ELITECOPY_WINDOW_COPYNAME"),this.copyDat[this.tabBtnIndex].name,this.copyDat[this.tabBtnIndex].reqLevel);
         this.copyName.height = this.copyName.textHeight + 5;
         this.copyName.y = this.background3.y + (110 - this.copyName.height) / 2;
      }
      
      public function sureToClickItem(param1:EliteCopyWindowCell) : void
      {
         if(!param1.lack)
         {
            API.client.requestHeroEnter(param1.copyId);
         }
         this.onCloseBtnClick(null);
      }
      
      private function get tabBtnIndex() : int
      {
         return this.tabBtnArr.indexOf(this.curSelectTabBtn);
      }
      
      private function createTabBtn() : void
      {
         var _loc2_:int = 0;
         var _loc3_:MButton3 = null;
         var _loc1_:int = int(this.copyDat.length);
         _loc2_ = 0;
         while(_loc2_ < _loc1_)
         {
            _loc3_ = new MTabButtonF();
            _loc3_.isScale9Grid = false;
            _loc3_.width = UIConfig.btn_width_five;
            _loc3_.x = 17 + _loc2_ * _loc3_.width;
            _loc3_.y = 45;
            _loc3_.text = this.copyDat[_loc2_].tabName + "";
            _loc3_.addEventListener(MouseEvent.CLICK,this.onClickTabBtn,false,0,true);
            addChild(_loc3_);
            this.tabBtnArr.push(_loc3_);
            _loc2_++;
         }
         this.curSelectTabBtn = this.tabBtnArr[0];
         this.curSelectTabBtn.enabled = false;
      }
      
      public function setData(param1:int, param2:Array) : void
      {
         this._maxEnter = param1;
         this.data = param2;
         this.createCell();
         this.setCopyName();
         this.setCellData();
         this.updateView();
      }
      
      private function sortOnCopyId(param1:Object, param2:Object) : Number
      {
         var _loc3_:int = int(param1.copyId);
         var _loc4_:int = int(param2.copyId);
         if(_loc3_ > _loc4_)
         {
            return 1;
         }
         if(_loc3_ < _loc4_)
         {
            return -1;
         }
         return 0;
      }
      
      private function newBackground() : void
      {
         this.background2 = new MYellow_background();
         this.background2.x = 5;
         this.background2.y = 39;
         this.background2.width = background.width - 12;
         this.background2.height = background.height - 45;
         addChild(this.background2);
         this.background3 = new MPane_background();
         this.background3.x = 11;
         this.background3.y = 65;
         this.background3.width = this.background2.width - 10;
         this.background3.height = 336;
         addChild(this.background3);
         title = LangUtil.get("ELITECOPY_WINDOW_TITLE");
         this.cellContaier = new Sprite();
         this.scrollPaneCell = new ScrollPane();
         this.scrollPaneCell.x = this.background3.x;
         this.scrollPaneCell.y = this.background3.y;
         this.scrollPaneCell.width = this.background3.width;
         this.scrollPaneCell.height = this.background3.height;
         this.scrollPaneCell.source = this.cellContaier;
         this.scrollPaneCell.verticalScrollPolicy = ScrollPolicy.ON;
         this.scrollPaneCell.horizontalScrollPolicy = ScrollPolicy.OFF;
         addChild(this.scrollPaneCell);
      }
   }
}

