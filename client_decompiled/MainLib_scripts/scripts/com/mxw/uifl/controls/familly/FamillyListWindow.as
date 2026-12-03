package com.mxw.uifl.controls.familly
{
   import com.mxw.common.data.CharacterConfig;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCheckBox;
   import com.mxw.uifl.base.controls.MComboBox;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.events.PageEvent;
   import com.mxw.uifl.base.utils.PageComponent;
   import fl.controls.List;
   import fl.data.DataProvider;
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   
   public class FamillyListWindow extends UIWindow
   {
      
      private static const LABEL_STRINGS:Array = [CN.FAMILLY_LIST_WINDOW_FAMILLY_NAME,CN.FAMILLY_LIST_WINDOW_ZU_ZHANG,CN.FAMILLY_LIST_WINDOW_ICON,CN.FAMILLY_LIST_WINDOW_RENSHU,CN.FAMILLY_LIST_WINDOW_LEVEL,CN.FAMILLY_LIST_WINDOW_JIAHUI_LEVEL,CN.FAMILLY_LIST_WINDOW_BOSS];
      
      private static const SORT_FIELDS:Array = ["famillyName","zhuZhang","icon","renShu","level","jiaHui","boss"];
      
      private var _xianShiLabel:MGlowLabel;
      
      private var _createJiaZhuBtn:MButton3;
      
      public var list:List;
      
      public var checkBox:MCheckBox;
      
      private var _yeComboBox:MComboBox;
      
      private var _pageComponent:PageComponent;
      
      private var listSkin:DisplayObject;
      
      private var _viewSource:Array;
      
      private var _source:Array;
      
      private var _meiYeLabel:MGlowLabel;
      
      public var isInit:Boolean;
      
      private var _jiaZhuBox:MComboBox;
      
      private var _isDesending:Boolean;
      
      private var _joinJiaZhuBtn:MButton3;
      
      private var _sortField:String = "level_jiaHui";
      
      public function FamillyListWindow()
      {
         super(620,370,true);
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         super.onCloseBtnClick(param1);
         ProgressView.hideProgress(this);
      }
      
      private function applyFilter() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         this._viewSource = new Array();
         switch(this._jiaZhuBox.selectedIndex)
         {
            case 0:
               this._viewSource = this._viewSource.concat(this._source);
               break;
            case 1:
               _loc1_ = int(this._source.length);
               _loc2_ = 0;
               while(_loc2_ < _loc1_)
               {
                  if(this._source[_loc2_].autoAccept)
                  {
                     this._viewSource.push(this._source[_loc2_]);
                  }
                  _loc2_++;
               }
               break;
            case 2:
               _loc1_ = int(this._source.length);
               _loc2_ = 0;
               while(_loc2_ < _loc1_)
               {
                  if(!this._source[_loc2_].autoAccept)
                  {
                     this._viewSource.push(this._source[_loc2_]);
                  }
                  _loc2_++;
               }
         }
      }
      
      private function updateList() : void
      {
         this.applyFilter();
         this.applySort();
         this.applyFenYe();
         this.updateCurrentPage();
      }
      
      private function getPage(param1:int) : Array
      {
         var _loc2_:int = (param1 - 1) * this._pageComponent.pageItems;
         var _loc3_:int = _loc2_ + this._pageComponent.pageItems;
         if(_loc3_ > this._viewSource.length)
         {
            _loc3_ = int(this._viewSource.length);
         }
         return this._viewSource.slice(_loc2_,_loc3_);
      }
      
      public function init() : void
      {
         if(FamillyManager.getInstance().myFamillyInfo.id != 0)
         {
            this._createJiaZhuBtn.enabled = this._joinJiaZhuBtn.enabled = false;
         }
         else
         {
            this._createJiaZhuBtn.enabled = this._joinJiaZhuBtn.enabled = true;
         }
      }
      
      private function sortComprareFun(param1:Object, param2:Object) : int
      {
         if(param1.flagLevel > param2.flagLevel)
         {
            return -1;
         }
         if(param1.flagLevel == param2.flagLevel)
         {
            if(param1.levelSum > param2.levelSum)
            {
               return -1;
            }
            if(param1.levelSum == param2.levelSum)
            {
               return 0;
            }
            return 1;
         }
         return 1;
      }
      
      override protected function createChildren() : void
      {
         var _loc3_:DisplayObject = null;
         super.createChildren();
         title = CN.FAMILLY_LIST_WINDOW_TITLE;
         this.listSkin = new MPane_background();
         this.listSkin.width = _contentBg.width - UIConfig.BORDER_GAP * 2;
         this.listSkin.height = _contentBg.height - UIConfig.BORDER_GAP - 30;
         this.listSkin.x = _contentBg.x + UIConfig.BORDER_GAP;
         this.listSkin.y = _contentBg.y + UIConfig.BORDER_GAP;
         addChild(this.listSkin);
         var _loc1_:Point = new Point();
         _loc1_.x = this.listSkin.x + UIConfig.BORDER_GAP;
         _loc1_.y = this.listSkin.y + UIConfig.BORDER_GAP;
         var _loc2_:Number = 57;
         this.createSanJiaoLable(LABEL_STRINGS[2],_loc1_,_loc2_,null);
         _loc1_.x += _loc2_;
         _loc2_ = 80;
         this.createSanJiaoLable(LABEL_STRINGS[0],_loc1_,_loc2_,this.clickSanJiaoLabelHandler,SORT_FIELDS[0]);
         _loc1_.x += _loc2_;
         _loc2_ = 83;
         this.createSanJiaoLable(LABEL_STRINGS[1],_loc1_,_loc2_,this.clickSanJiaoLabelHandler,SORT_FIELDS[1]);
         _loc1_.x += _loc2_;
         _loc2_ = 71;
         this.createSanJiaoLable(LABEL_STRINGS[3],_loc1_,_loc2_,this.clickSanJiaoLabelHandler,SORT_FIELDS[3]);
         _loc1_.x += _loc2_;
         _loc2_ = 71;
         this.createSanJiaoLable(LABEL_STRINGS[4],_loc1_,_loc2_,this.clickSanJiaoLabelHandler,SORT_FIELDS[4]);
         _loc1_.x += _loc2_;
         _loc2_ = 107;
         this.createSanJiaoLable(LABEL_STRINGS[5],_loc1_,_loc2_,this.clickSanJiaoLabelHandler,SORT_FIELDS[5]);
         _loc1_.x += _loc2_;
         _loc2_ = 110;
         this.createSanJiaoLable(LABEL_STRINGS[6],_loc1_,_loc2_,this.clickSanJiaoLabelHandler,SORT_FIELDS[6],false);
         _loc3_ = new LineHPicF();
         _loc3_.width = this.listSkin.width - UIConfig.BORDER_GAP * 2;
         _loc3_.x = this.listSkin.x + UIConfig.BORDER_GAP;
         _loc3_.y = _loc1_.y + 20;
         addChild(_loc3_);
         this.list = new List();
         this.list.x = _loc3_.x;
         this.list.y = _loc3_.y + 4;
         this.list.width = _loc3_.width;
         this.list.height = this.listSkin.height + this.listSkin.y - this.list.y - 3;
         this.list.rowHeight = 23;
         this.list.setStyle("cellRenderer",FamillyListItemRenderer);
         addChild(this.list);
         this._meiYeLabel = new MGlowLabel();
         this._meiYeLabel.color = 16777215;
         this._meiYeLabel.text = CN.FAMILLY_GONGXIAN_WINDOW_PAGE_COMPONENT;
         this._meiYeLabel.adjustContent = false;
         this._meiYeLabel.width = 28;
         this._meiYeLabel.setPosition(_loc3_.x + 10,this.list.y + this.list.height + 6);
         addChild(this._meiYeLabel);
         this._yeComboBox = new MComboBox();
         this._yeComboBox.width = 60;
         this._yeComboBox.dataProvider = new DataProvider(UIConfig.fenYeSelection);
         this._yeComboBox.x = this._meiYeLabel.x + this._meiYeLabel.width + 2;
         this._yeComboBox.y = this._meiYeLabel.y;
         addChild(this._yeComboBox);
         this._yeComboBox.addEventListener(Event.CHANGE,this.yeBoxChangeHandler,false,0,true);
         this._xianShiLabel = new MGlowLabel();
         this._xianShiLabel.color = 16777215;
         this._xianShiLabel.text = CN.FAMILLY_LIST_WINDOW_SHOW;
         this._xianShiLabel.adjustContent = false;
         this._xianShiLabel.width = 28;
         this._xianShiLabel.setPosition(this._yeComboBox.x + this._yeComboBox.width + 20,this._meiYeLabel.y);
         addChild(this._xianShiLabel);
         this._jiaZhuBox = new MComboBox();
         this._jiaZhuBox.width = 90;
         this._jiaZhuBox.dataProvider = new DataProvider([CN.FAMILLY_LIST_WINDOW_FAMILLY_ALL,CN.FAMILLY_LIST_WINDOW_ZIDONG_ZHAOREN,CN.FAMILLY_LIST_WINDOW_ZHAOREN_YANZHENG]);
         this._jiaZhuBox.x = this._xianShiLabel.x + this._xianShiLabel.width + 2;
         this._jiaZhuBox.y = this._yeComboBox.y;
         addChild(this._jiaZhuBox);
         this._jiaZhuBox.addEventListener(Event.CHANGE,this.jiaZhuBoxChangeHandler,false,0,true);
         this.checkBox = new MCheckBoxF();
         this.checkBox.x = this._jiaZhuBox.x + this._jiaZhuBox.width + 5;
         this.checkBox.y = this._yeComboBox.y + 1;
         this.checkBox.text = CN.FAMILLY_LIST_WINDOW_ZIDONG_TONGYI;
         this.checkBox.isScale9Grid = false;
         this.checkBox.width = 345;
         addChild(this.checkBox);
         this.checkBox.selected = true;
         this.checkBox.addEventListener(MouseEvent.CLICK,this.checkBoxChangeHandler,false,0,true);
         this._createJiaZhuBtn = new MButtonF();
         this._createJiaZhuBtn.width = UIConfig.btn_width_four;
         this._createJiaZhuBtn.text = CN.FAMILLY_LIST_WINDOW_CREATE_JIAZU;
         this._createJiaZhuBtn.x = 150;
         this._createJiaZhuBtn.y = _height - this._createJiaZhuBtn.height - UIConfig.BORDER_GAP;
         addChild(this._createJiaZhuBtn);
         this._createJiaZhuBtn.addEventListener(MouseEvent.CLICK,this.createJiaZhuHandler,false,0,true);
         this._pageComponent = new PageComponent(0);
         this._pageComponent.x = this._createJiaZhuBtn.x + this._createJiaZhuBtn.width + 45;
         this._pageComponent.y = this._createJiaZhuBtn.y + 2;
         addChild(this._pageComponent);
         this._pageComponent.addEventListener(PageEvent.SET_PAGE,this.updatePageHanlder,false,0,true);
         this._joinJiaZhuBtn = new MButtonF();
         this._joinJiaZhuBtn.width = UIConfig.btn_width_four;
         this._joinJiaZhuBtn.text = CN.FAMILLY_LIST_WINDOW_JOIN_JIAZU;
         this._joinJiaZhuBtn.x = this._pageComponent.x + this._pageComponent.width + 45;
         this._joinJiaZhuBtn.y = this._createJiaZhuBtn.y;
         this._joinJiaZhuBtn.isDelay = true;
         addChild(this._joinJiaZhuBtn);
         this._joinJiaZhuBtn.addEventListener(MouseEvent.CLICK,this.joinJiaZhuHandler,false,0,true);
      }
      
      private function updateCurrentPage() : void
      {
         this.list.dataProvider = new DataProvider(this.getPage(this._pageComponent.currentPage));
      }
      
      override public function initWindow() : void
      {
         var _loc1_:CharacterConfig = CharacterConfig.getInstance();
         this.checkBox.selected = _loc1_.banghuiAutoAcceptInvite;
      }
      
      private function yeBoxChangeHandler(param1:Event) : void
      {
         this.applyFenYe();
         this.updateCurrentPage();
      }
      
      private function checkBoxChangeHandler(param1:Event) : void
      {
         var _loc2_:CharacterConfig = CharacterConfig.getInstance();
         _loc2_.banghuiAutoAcceptInvite = this.checkBox.selected;
         _loc2_.synch();
      }
      
      private function updatePageHanlder(param1:PageEvent) : void
      {
         this.updateCurrentPage();
      }
      
      private function applySort() : void
      {
         switch(this._sortField)
         {
            case SORT_FIELDS[0]:
               this._viewSource.sortOn("name",Array.CASEINSENSITIVE);
               break;
            case SORT_FIELDS[1]:
               this._viewSource.sortOn("leader",Array.CASEINSENSITIVE);
               break;
            case SORT_FIELDS[2]:
               this._viewSource.sortOn("flagLevel",Array.NUMERIC | Array.DESCENDING);
               break;
            case SORT_FIELDS[3]:
               this._viewSource.sortOn("memberCount",Array.NUMERIC | Array.DESCENDING);
               break;
            case SORT_FIELDS[4]:
               this._viewSource.sortOn("levelSum",Array.NUMERIC | Array.DESCENDING);
               break;
            case SORT_FIELDS[6]:
               this._viewSource.sortOn("bossSum",Array.NUMERIC | Array.DESCENDING);
               break;
            case SORT_FIELDS[5]:
               this._viewSource.sortOn("flagLevel",Array.NUMERIC | Array.DESCENDING);
               break;
            case "level_jiaHui":
               this._viewSource.sort(this.sortComprareFun);
         }
      }
      
      private function applyFenYe() : void
      {
         this._pageComponent.reset(this._viewSource.length,int(this._yeComboBox.selectedItem.data));
      }
      
      private function jiaZhuBoxChangeHandler(param1:Event) : void
      {
         this.applyFilter();
         this.applyFenYe();
         this.updateCurrentPage();
      }
      
      private function createSanJiaoLable(param1:String, param2:Point, param3:Number, param4:Function = null, param5:String = "", param6:Boolean = true) : void
      {
         var _loc8_:DisplayObject = null;
         var _loc7_:SanJiaoLabel = new SanJiaoLabel();
         _loc7_.setText(param1,param4,param3);
         _loc7_.x = param2.x;
         _loc7_.y = param2.y;
         _loc7_.sortField = param5;
         addChild(_loc7_);
         if(param6)
         {
            _loc8_ = new TableSeparatorLineF();
            _loc8_.x = param2.x + param3;
            _loc8_.y = param2.y;
            addChild(_loc8_);
         }
      }
      
      private function createJiaZhuHandler(param1:Event) : void
      {
         FamillyManager.getInstance().showWindow(UIConfig.FAMILLY_CREATE_WINDOW);
      }
      
      public function initView() : void
      {
         ProgressView.showProgress(this);
         this._yeComboBox.selectedIndex = 0;
         this._jiaZhuBox.selectedIndex = 0;
         this.list.dataProvider = new DataProvider([]);
      }
      
      private function joinJiaZhuHandler(param1:Event) : void
      {
         var _loc2_:int = 0;
         if(this.list.selectedItem)
         {
            _loc2_ = int(this.list.selectedItem.id);
            FamillyManager.getInstance().joinFamilly(_loc2_);
         }
      }
      
      public function clickSanJiaoLabelHandler(param1:SanJiaoLabel) : void
      {
         this._sortField = param1.sortField;
         this._isDesending = !param1.selected;
         this.applySort();
         this.updateCurrentPage();
      }
      
      public function setFamillyes(param1:Array) : void
      {
         ProgressView.hideProgress(this);
         this._source = param1;
         if(parent)
         {
            this.init();
            this.updateList();
         }
      }
   }
}

