package com.mxw.uifl.controls.stall
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MComboBox;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MTextInput2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.controls.component.CommonListSkin2;
   import com.mxw.uifl.events.StallEvent;
   import fl.controls.List;
   import fl.data.DataProvider;
   import fl.events.ListEvent;
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.text.TextFormat;
   
   public class StallListWindow extends UIWindow
   {
      
      private var _searchTags:Array = [{
         "label":CN.STALL_LIST_WINDOW_IS_ITEM_NAME,
         "data":1
      },{
         "label":CN.STALL_LIST_WINDOW_IS_TANWEI_NAME,
         "data":0
      },{
         "label":CN.STALL_LIST_WINDOW_IS_PET_NAME,
         "data":2
      }];
      
      private var _searchBox:MComboBox;
      
      private var _pageSize:int = 11;
      
      private var _quickKey:int = 1;
      
      private var _requestPageIndex:int;
      
      private var _searchBtn:MButton3;
      
      private var _keyInput:MTextInput2;
      
      private var _nextPageBtn:MButton3;
      
      private var _searchKey:String = "";
      
      private var _refreshBtn:MButton3;
      
      private var _lastPageBtn:MButton3;
      
      private var _listBg:CommonListSkin2;
      
      private var _pageLabel:MLabel;
      
      private var _totalLabel:MLabel;
      
      private var _keyLabel:MLabel;
      
      private var _viewStallBtn:MButton3;
      
      private var _pages:Array = [];
      
      private var _progressLabel:MLabel;
      
      private var _prePageBtn:MButton3;
      
      private var _firstPageBtn:MButton3;
      
      private var _quickSearchLabel:MLabel;
      
      private var _viewUserInfoBtn:MButton3;
      
      private var _currentPage:int = 0;
      
      private var _totalPage:int = 10;
      
      private var _totalStalls:int;
      
      private var _isInit:Boolean = false;
      
      private var _list:List;
      
      public function StallListWindow()
      {
         super(474,378,true);
      }
      
      private function searchHandler(param1:MouseEvent) : void
      {
         if(this._keyInput.text == "")
         {
            MDialog.showMessageDialog(CN.STALL_LIST_WINDOW_INPUT_KEY,stage);
            return;
         }
         this._quickKey = this._searchBox.selectedItem.data;
         this._searchKey = this._keyInput.text;
         this.loadPage(0);
      }
      
      private function updateButtonState() : void
      {
         if(this._currentPage > 0)
         {
            this._firstPageBtn.enabled = true;
            this._prePageBtn.enabled = true;
         }
         else
         {
            this._firstPageBtn.enabled = false;
            this._prePageBtn.enabled = false;
         }
         if(this._currentPage < this._totalPage - 1)
         {
            this._nextPageBtn.enabled = true;
            this._lastPageBtn.enabled = true;
         }
         else
         {
            this._nextPageBtn.enabled = false;
            this._lastPageBtn.enabled = false;
         }
         if(this._totalPage > 0)
         {
            this._pageLabel.text = this._currentPage + 1 + " / " + this._totalPage;
         }
      }
      
      private function viewUserInfoHandler(param1:MouseEvent) : void
      {
         if(this._list.selectedItem)
         {
            if(this._list.selectedItem.payerId != API.dataCenter.stats.id)
            {
               API.ui.clickCharacter(this._list.selectedItem.payerId);
            }
            else
            {
               API.ui.content.setDOShow2(API.ui.content.charWindow,true);
            }
         }
      }
      
      public function init() : void
      {
         this.loadPage(0);
         this._isInit = true;
      }
      
      private function quickSearchHandler(param1:Event) : void
      {
         this._quickKey = this._searchBox.selectedItem.data;
         this.loadPage(0);
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         super.onCloseBtnClick(param1);
      }
      
      private function loadPage(param1:int) : void
      {
         this.showProgress();
         this._requestPageIndex = param1;
         var _loc2_:StallEvent = new StallEvent(StallEvent.STALL_GET_PAGE);
         var _loc3_:Object = new Object();
         _loc3_.startIndex = param1 * this._pageSize;
         _loc3_.quickKey = this._quickKey;
         _loc3_.searchKey = this._searchKey;
         _loc3_.endIndex = _loc3_.startIndex + this._pageSize;
         _loc2_.data = _loc3_;
         EventManager.dispatchEvent(_loc2_);
      }
      
      public function get currentPage() : int
      {
         return this._currentPage;
      }
      
      private function createListLable(param1:String, param2:Point, param3:Number, param4:Boolean = true) : void
      {
         var _loc6_:DisplayObject = null;
         var _loc5_:MGlowLabel = new MGlowLabel();
         _loc5_.adjustContent = false;
         _loc5_.color = UIConfig.UI_WHITE;
         _loc5_.align = "center";
         _loc5_.setPosition(param2.x,param2.y - 2);
         _loc5_.setSize(param3,20);
         _loc5_.text = param1;
         addChild(_loc5_);
         if(param4)
         {
            _loc6_ = new TableSeparatorLineF();
            _loc6_.x = param2.x + param3;
            _loc6_.y = param2.y;
            addChild(_loc6_);
         }
      }
      
      private function prePageHandler(param1:MouseEvent) : void
      {
         if(this._currentPage > 0)
         {
            this.loadPage(this._currentPage - 1);
         }
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         title = CN.STALL_LIST_WINDOW_TITLE;
         this._listBg = new CommonListSkin2(_contentBg.width - UIConfig.BORDER_GAP * 2,269,11);
         this._listBg.y = _contentBg.y + UIConfig.BORDER_GAP;
         this._listBg.x = _contentBg.x + UIConfig.BORDER_GAP;
         addChild(this._listBg);
         var _loc1_:Array = LangUtil.get("STALL_LIST_WINDOW_LIST_TITLE").split(",");
         var _loc2_:Point = new Point(this._listBg.x + 2,this._listBg.y + 5);
         var _loc3_:Number = 48;
         this.createListLable(_loc1_[0],_loc2_,_loc3_);
         _loc2_.x += _loc3_ + 2;
         _loc3_ = 116;
         this.createListLable(_loc1_[1],_loc2_,_loc3_);
         _loc2_.x += _loc3_ + 2;
         _loc3_ = 94;
         this.createListLable(_loc1_[2],_loc2_,_loc3_);
         _loc2_.x += _loc3_ + 2;
         _loc3_ = 44;
         this.createListLable(_loc1_[3],_loc2_,_loc3_);
         _loc2_.x += _loc3_ + 2;
         _loc3_ = 66;
         this.createListLable(_loc1_[4],_loc2_,_loc3_);
         _loc2_.x += _loc3_ + 2;
         _loc3_ = 66;
         this.createListLable(_loc1_[5],_loc2_,_loc3_,false);
         this._list = new List();
         this._list.x = this._listBg.x + 3;
         this._list.y = _loc2_.y + 21;
         this._list.width = this._listBg.width - 6;
         this._list.height = 240;
         this._list.setStyle("cellRenderer",StallListItemRenderer);
         this._list.rowHeight = 22;
         this._list.addEventListener(ListEvent.ITEM_DOUBLE_CLICK,this.viewStallHandler);
         addChild(this._list);
         this._list.verticalScrollPolicy = "off";
         var _loc4_:Number = this._list.y + this._list.height + 6;
         this._quickSearchLabel = this.cretateLabel(this._listBg.x,_loc4_);
         this._quickSearchLabel.text = CN.STALL_LIST_WINDOW_QUICK_SEARCH;
         this._quickSearchLabel.align = "right";
         this._quickSearchLabel.adjustContent = false;
         this._quickSearchLabel.width = 88;
         this._searchBox = new MComboBox();
         this._searchBox.x = this._quickSearchLabel.x + this._quickSearchLabel.width;
         this._searchBox.y = _loc4_;
         this._searchBox.width = 105;
         this._searchBox.dataProvider = new DataProvider(this._searchTags);
         addChild(this._searchBox);
         this._keyLabel = this.cretateLabel(this._searchBox.x + this._searchBox.width + 15,_loc4_);
         this._keyLabel.text = CN.STALL_LIST_WINDOW_KEY;
         this._keyLabel.adjustContent = false;
         this._keyLabel.width = 50;
         this._keyInput = new MTextInput2();
         this._keyInput.enableInput = true;
         this._keyInput.setPosition(this._keyLabel.x + 50,_loc4_ + 2);
         addChild(this._keyInput);
         this._searchBtn = this.createButton(new Point(this._keyInput.x + this._keyInput.width + 5,_loc4_),this.searchHandler,CN.TROOP_SEARCH_BTN);
         this._searchBtn.width = UIConfig.btn_width_two;
         this._totalLabel = this.cretateLabel(15,_height - 28);
         this._totalLabel.adjustContent = false;
         this._totalLabel.setSize(60,20);
         this._refreshBtn = this.createButton(new Point(this._totalLabel.x + this._totalLabel.width + 5,_height - UIConfig.BORDER_GAP - 22),this.refreshHandler,CN.DEFFOR_DESINATION_REFURBISH,MButtonF);
         this._refreshBtn.width = UIConfig.btn_width_two;
         this._firstPageBtn = this.createButton(new Point(this._refreshBtn.x + this._refreshBtn.width + 10,this._refreshBtn.y + 2),this.firstPageHandler,null,MPageFirstBtnF);
         this._prePageBtn = this.createButton(new Point(this._firstPageBtn.x + this._firstPageBtn.width + 10,this._refreshBtn.y + 2),this.prePageHandler,null,MPagePreBtnF);
         this._pageLabel = this.cretateLabel(this._prePageBtn.x + this._prePageBtn.width,this._totalLabel.y);
         this._pageLabel.adjustContent = false;
         this._pageLabel.setSize(50,20);
         this._nextPageBtn = this.createButton(new Point(this._prePageBtn.x + this._prePageBtn.width + 50,this._refreshBtn.y + 2),this.nextPageHandler,null,MPageNextBtnF);
         this._lastPageBtn = this.createButton(new Point(this._nextPageBtn.x + this._nextPageBtn.width + 10,this._refreshBtn.y + 2),this.lastPageHandler,null,MPageEndBtnF);
         this._viewStallBtn = this.createButton(new Point(this._lastPageBtn.x + this._lastPageBtn.width + 10,this._refreshBtn.y),this.viewStallHandler,CN.SELECT_TANWEI,MButtonF);
         this._viewStallBtn.width = UIConfig.btn_width_four;
         this._viewUserInfoBtn = this.createButton(new Point(this._viewStallBtn.x + this._viewStallBtn.width + 10,this._refreshBtn.y),this.viewUserInfoHandler,CN.POPUP_QUERY,MButtonF);
         this._viewUserInfoBtn.width = UIConfig.btn_width_four;
         this._progressLabel = new MLabel();
         this._progressLabel.setPosition((_width - 140) / 2,(_height - 20) / 2);
         this._progressLabel.text = CN.STALL_LIST_WINDOW_PROGRESS;
         addChild(this._progressLabel);
         this._progressLabel.visible = false;
      }
      
      public function get pageSize() : int
      {
         return this._pageSize;
      }
      
      private function showProgress(param1:Boolean = true) : void
      {
         this._progressLabel.visible = param1;
         this._nextPageBtn.enabled = !param1;
         this._lastPageBtn.enabled = !param1;
         this._firstPageBtn.enabled = !param1;
         this._prePageBtn.enabled = !param1;
         this._refreshBtn.enabled = !param1;
         this._searchBtn.enabled = !param1;
      }
      
      private function createButton(param1:Point, param2:Function, param3:String = null, param4:Class = null) : MButton3
      {
         if(param4 == null)
         {
            param4 = MButtonF;
         }
         var _loc5_:MButton3 = new param4() as MButton3;
         if(param3)
         {
            _loc5_.text = param3;
         }
         _loc5_.x = param1.x;
         _loc5_.y = param1.y;
         _loc5_.isDelay = true;
         _loc5_.addEventListener(MouseEvent.CLICK,param2,false,0,true);
         addChild(_loc5_);
         return _loc5_;
      }
      
      private function nextPageHandler(param1:MouseEvent) : void
      {
         if(this._currentPage < this._totalPage - 1)
         {
            this.loadPage(this._currentPage + 1);
         }
      }
      
      private function lastPageHandler(param1:MouseEvent) : void
      {
         this.loadPage(this._totalPage - 1);
      }
      
      private function viewStallHandler(param1:Event) : void
      {
         if(this._list.selectedItem)
         {
            API.ui.viewStall(this._list.selectedItem.payerId);
         }
      }
      
      public function setPageData(param1:int, param2:Array) : void
      {
         this.showProgress(false);
         this._currentPage = this._requestPageIndex;
         this._totalStalls = param1;
         this._totalLabel.text = CN.STALL_LIST_WINDOW_TOTAL + this._totalStalls;
         this._totalPage = Math.ceil(param1 / this._pageSize);
         this._pages = param2;
         this._list.dataProvider = new DataProvider(this._pages);
         this.updateButtonState();
      }
      
      private function cretateLabel(param1:Number, param2:Number) : MLabel
      {
         var _loc3_:MLabel = new MGlowLabel();
         _loc3_.showTip = false;
         var _loc4_:TextFormat = new TextFormat();
         _loc4_.size = 12;
         _loc4_.align = "center";
         _loc4_.color = 16777215;
         _loc3_.textFormat = _loc4_;
         _loc3_.setPosition(param1,param2);
         addChild(_loc3_);
         return _loc3_;
      }
      
      private function firstPageHandler(param1:MouseEvent) : void
      {
         this.loadPage(0);
      }
      
      private function refreshHandler(param1:MouseEvent) : void
      {
         this._quickKey = 1;
         this._searchKey = "";
         this.loadPage(this._currentPage);
      }
   }
}

