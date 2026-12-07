package com.mxw.uifl.controls.familly
{
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.LangUtilUI;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MComboBox;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MTextInput2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.events.PageEvent;
   import com.mxw.uifl.base.utils.PageComponent;
   import com.mxw.uifl.controls.component.LeafBorder;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import fl.controls.List;
   import fl.data.DataProvider;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   
   public class FamillyGongXianWindow extends UIWindow
   {
      
      private static const LABEL_STRINGS:Array = [CN.FAMILLY_GONGXIAN_WINDOW_NAME,CN.FAMILLY_GONGXIAN_WINDOW_LEVEL,CN.FAMILLY_GONGXIAN_WINDOW_ZHIWU,LangUtil.get("FAMILLY_JIAZUSHUJI"),CN.FAMILLY_GONGXIAN_WINDOW_MONEY,LangUtil.get("FAMILLY_ZONGGONGXIAN"),LangUtil.get("FAMILLY_ZHOUGONGSHUJI"),LangUtil.get("FAMILLY_ZHOUGONGJINBI"),LangUtil.get("FAMILLY_ZHOUGONGXIAN")];
      
      private static const SORT_FIELDS:Array = ["name","level","zhiWu","zhushu","money","gongXian","zhouzhushu","zhoumoney","zhougongXian"];
      
      private var _list:List;
      
      private var _moneyInput:MTextInput2;
      
      private var iconImg:MovieClip;
      
      private var _data:Object;
      
      private var _gongXianMoneyBtn:MButton3;
      
      private var _leftMoney:MTextInput2;
      
      private var _pageComponent:PageComponent;
      
      private var _source:Array;
      
      private var _comboBox:MComboBox;
      
      private var _viewSource:Array = [];
      
      private var _gongXianInfo:Object;
      
      private var _gongXianLingPaiBtn:MButton3;
      
      private var _isDesending:Boolean;
      
      private var _sortField:String = "name";
      
      private var _itemCells:Array = [];
      
      public function FamillyGongXianWindow()
      {
         super(610,408,true);
         dats = [ImgType.FuZhuWuPin];
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         super.onCloseBtnClick(param1);
         ProgressView.hideProgress(this);
      }
      
      private function updateList() : void
      {
         this._viewSource = this._source;
         if(parent)
         {
            this.applySort();
            this.applyFenYe();
            this.updateCurrentPage();
         }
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
      
      public function updateMembers(param1:Array) : void
      {
         this._gongXianInfo.members = param1;
         this._source = this._gongXianInfo.members;
         this.updateList();
      }
      
      private function yeBoxChangeHandler(param1:Event) : void
      {
         this.applyFenYe();
         this.updateCurrentPage();
      }
      
      private function updateCurrentPage() : void
      {
         this._list.dataProvider = new DataProvider(this.getPage(this._pageComponent.currentPage));
      }
      
      private function gongXianTongQianHandler(param1:MouseEvent) : void
      {
         FamillyManager.getInstance().showWindow(UIConfig.ZHU_GONG_MONEY_WINDOW);
      }
      
      override protected function createChildren() : void
      {
         var _loc8_:MGlowLabel = null;
         var _loc10_:Point = null;
         super.createChildren();
         title = CN.FAMILLY_GONGXIAN_WINDOW_TITLE;
         var _loc1_:LeafBorder = new LeafBorder(30);
         _loc1_.width = _contentBg.width - UIConfig.BORDER_GAP * 2;
         _loc1_.height = 68;
         _loc1_.x = _contentBg.x + UIConfig.BORDER_GAP;
         _loc1_.y = _contentBg.y + UIConfig.BORDER_GAP + 14;
         addChild(_loc1_);
         _loc1_.labelText = LangUtilUI.get("UI_68");
         var _loc2_:LeafBorder = new LeafBorder(30);
         _loc2_.x = _loc1_.x;
         _loc2_.y = _loc1_.y + _loc1_.height + 20;
         _loc2_.width = _loc1_.width;
         _loc2_.height = _contentBg.y + _contentBg.height - UIConfig.BORDER_GAP - _loc2_.y;
         addChild(_loc2_);
         _loc2_.labelText = LangUtilUI.get("UI_67");
         var _loc3_:SimpleItemCell = new SimpleItemCell();
         _loc3_.x = _loc1_.x + 40;
         _loc3_.y = _loc1_.y + (_loc1_.height - _loc3_.height) / 2;
         addChild(_loc3_);
         var _loc4_:SimpleItemCell = new SimpleItemCell();
         _loc4_.x = _loc3_.x + _loc3_.width + 20;
         _loc4_.y = _loc3_.y;
         addChild(_loc4_);
         var _loc5_:SimpleItemCell = new SimpleItemCell();
         _loc5_.x = _loc4_.x + _loc4_.width + 5;
         _loc5_.y = _loc3_.y;
         addChild(_loc5_);
         var _loc6_:SimpleItemCell = new SimpleItemCell();
         _loc6_.x = _loc5_.x + _loc5_.width + 5;
         _loc6_.y = _loc3_.y;
         addChild(_loc6_);
         var _loc7_:SimpleItemCell = new SimpleItemCell();
         _loc7_.x = _loc6_.x + _loc6_.width + 5;
         _loc7_.y = _loc3_.y;
         addChild(_loc7_);
         this._itemCells.push(_loc3_);
         this._itemCells.push(_loc4_);
         this._itemCells.push(_loc5_);
         this._itemCells.push(_loc6_);
         this._itemCells.push(_loc7_);
         _loc8_ = this.createLabel(_loc7_.x + _loc7_.width + 40,_loc1_.y + UIConfig.BORDER_GAP,CN.FAMILLY_GONGXIAN_WINDOW_GONGXIAN_CUNLIANG,UIConfig.UI_ORANGE);
         this._gongXianMoneyBtn = this.createButton(_loc8_.x,_loc8_.y + _loc8_.height + 10,CN.FAMILLY_GONGXIAN_WINDOW_GONGXIAN_MONEY,this.gongXianTongQianHandler);
         this._gongXianMoneyBtn.isScale9Grid = false;
         this._gongXianMoneyBtn.width = UIConfig.btn_width_four;
         this._gongXianLingPaiBtn = this.createButton(_loc8_.x + this._gongXianMoneyBtn.width + 15,this._gongXianMoneyBtn.y,CN.FAMILLY_GONGXIAN_WINDOW_GONGXIAN_BOOK,this.gongXianLinPaiHandler);
         this._gongXianLingPaiBtn.isScale9Grid = false;
         this._gongXianLingPaiBtn.width = UIConfig.btn_width_four;
         this._moneyInput = new MTextInput2();
         var _loc9_:DisplayObject = new MIconGoldCoinF();
         _loc9_.x = _loc8_.x + _loc8_.width + 3;
         _loc9_.y = _loc8_.y + 5;
         this._moneyInput.paddingLeft = 20;
         this._moneyInput.align = "left";
         this._moneyInput.setPosition(_loc8_.x + _loc8_.width + 1,_loc8_.y + 3);
         addChild(this._moneyInput);
         addChild(_loc9_);
         this._moneyInput.enableInput = false;
         _loc10_ = new Point();
         _loc10_.x = _loc2_.x + UIConfig.CONTENT_GAP;
         _loc10_.y = _loc2_.y + UIConfig.CONTENT_GAP;
         var _loc11_:Number = 70;
         this.createSanJiaoLable(LABEL_STRINGS[0],_loc10_,_loc11_,this.clickSanJiaoLabelHandler,SORT_FIELDS[0]);
         _loc10_.x += _loc11_;
         _loc11_ = 45;
         this.createSanJiaoLable(LABEL_STRINGS[1],_loc10_,_loc11_,this.clickSanJiaoLabelHandler,SORT_FIELDS[1]);
         _loc10_.x += _loc11_;
         _loc11_ = 66;
         this.createSanJiaoLable(LABEL_STRINGS[2],_loc10_,_loc11_,this.clickSanJiaoLabelHandler,SORT_FIELDS[2]);
         _loc10_.x += _loc11_;
         _loc11_ = 66;
         this.createSanJiaoLable(LABEL_STRINGS[3],_loc10_,_loc11_,this.clickSanJiaoLabelHandler,SORT_FIELDS[3]);
         _loc10_.x += _loc11_;
         _loc11_ = 66;
         this.createSanJiaoLable(LABEL_STRINGS[4],_loc10_,_loc11_,this.clickSanJiaoLabelHandler,SORT_FIELDS[4]);
         _loc10_.x += _loc11_;
         _loc11_ = 58;
         this.createSanJiaoLable(LABEL_STRINGS[5],_loc10_,_loc11_,this.clickSanJiaoLabelHandler,SORT_FIELDS[5]);
         _loc10_.x += _loc11_;
         _loc11_ = 66;
         this.createSanJiaoLable(LABEL_STRINGS[6],_loc10_,_loc11_,this.clickSanJiaoLabelHandler,SORT_FIELDS[6]);
         _loc10_.x += _loc11_;
         _loc11_ = 66;
         this.createSanJiaoLable(LABEL_STRINGS[7],_loc10_,_loc11_,this.clickSanJiaoLabelHandler,SORT_FIELDS[7]);
         _loc10_.x += _loc11_;
         _loc11_ = 58;
         this.createSanJiaoLable(LABEL_STRINGS[8],_loc10_,_loc11_,this.clickSanJiaoLabelHandler,SORT_FIELDS[8],false);
         var _loc12_:DisplayObject = new LineHPicF();
         _loc12_.width = _loc2_.width - UIConfig.BORDER_GAP * 2;
         _loc12_.x = _loc2_.x + UIConfig.BORDER_GAP;
         _loc12_.y = _loc10_.y + 20;
         addChild(_loc12_);
         this._list = new List();
         this._list.rowHeight = 23;
         this._list.x = _loc2_.x + UIConfig.CONTENT_GAP;
         this._list.y = _loc12_.y + 4;
         this._list.width = _loc2_.width - UIConfig.CONTENT_GAP * 2;
         this._list.height = 160;
         this._list.setStyle("cellRenderer",FamillyGongXianItemRenderer);
         addChild(this._list);
         var _loc13_:DisplayObject = new LineHPicF();
         _loc13_.width = _loc12_.width;
         _loc13_.x = _loc12_.x;
         _loc13_.y = this._list.y + this._list.height + 2;
         addChild(_loc13_);
         this._pageComponent = new PageComponent(0);
         this._pageComponent.x = (_width - this._pageComponent.width) / 2;
         this._pageComponent.y = _loc2_.y + _loc2_.height - this._pageComponent.height - UIConfig.BORDER_GAP;
         addChild(this._pageComponent);
         this._pageComponent.addEventListener(PageEvent.SET_PAGE,this.updatePageHanlder,false,0,true);
         var _loc14_:MGlowLabel = this.createLabel(_loc2_.x + _loc2_.width - 95,this._pageComponent.y - 3,CN.FAMILLY_GONGXIAN_WINDOW_PAGE_COMPONENT,UIConfig.UI_WHITE);
         _loc14_.adjustContent = false;
         _loc14_.width = 28;
         this._comboBox = new MComboBox();
         this._comboBox.width = 60;
         this._comboBox.dataProvider = new DataProvider(UIConfig.fenYeSelection);
         this._comboBox.x = _loc14_.x + _loc14_.width;
         this._comboBox.y = _loc14_.y;
         addChild(this._comboBox);
         this._comboBox.addEventListener(Event.CHANGE,this.yeBoxChangeHandler,false,0,true);
         this._leftMoney = new MTextInput2();
         this._leftMoney.hasGlow = true;
         this._leftMoney.width = 100;
         this._leftMoney.setPosition(120,_height - this._leftMoney.height - UIConfig.BORDER_GAP);
         this._leftMoney.enableInput = false;
         addChild(this._leftMoney);
         var _loc15_:MGlowLabel = this.createLabel(10,this._leftMoney.y,CN.FAMILLY_GONGXIAN_WINDOW_CURRENT_SHENGYUZHI,UIConfig.UI_WHITE);
         _loc15_.adjustContent = false;
         _loc15_.width = 110;
         var _loc16_:MGlowLabel = this.createLabel(_width - 285,_loc15_.y,CN.FAMILLY_GONGXIAN_WINDOW_XUEXI_JIAZU_SKILL,UIConfig.UI_ORANGE);
         _loc16_.adjustContent = false;
         _loc16_.align = "right";
         _loc16_.width = 280;
         this.iconImg = new UISwfMovieClipAgent("UISwf_FamillyShop_ShopIcon",true).mcIgnoreLoading;
         addChild(this.iconImg);
         this.iconImg.x = this._leftMoney.x + 1;
         this.iconImg.y = this._leftMoney.y + 2;
      }
      
      private function gongXianLinPaiHandler(param1:MouseEvent) : void
      {
         FamillyManager.getInstance().showWindow(UIConfig.ZHU_GONG_LING_WINDOW);
      }
      
      private function sortComprareFun(param1:Object, param2:Object) : int
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         switch(this._sortField)
         {
            case SORT_FIELDS[3]:
               _loc3_ = int(param1.shujiCount);
               _loc4_ = int(param2.shujiCount);
               break;
            case SORT_FIELDS[4]:
               _loc3_ = int(param1.contri.money);
               _loc4_ = int(param2.contri.money);
               break;
            case SORT_FIELDS[6]:
               _loc3_ = int(param1.weeklyShujiCount);
               _loc4_ = int(param2.weeklyShujiCount);
               break;
            case SORT_FIELDS[7]:
               _loc3_ = int(param1.weeklyContri.money);
               _loc4_ = int(param2.weeklyContri.money);
         }
         if(_loc3_ > _loc4_)
         {
            return -1;
         }
         if(_loc3_ == _loc4_)
         {
            return 0;
         }
         return 1;
      }
      
      private function updatePageHanlder(param1:PageEvent) : void
      {
         this.updateCurrentPage();
      }
      
      public function setGongXianLeafValue(param1:Number) : void
      {
         this._leftMoney.text = param1 + "";
      }
      
      private function applySort() : void
      {
         switch(this._sortField)
         {
            case SORT_FIELDS[0]:
               this._viewSource.sortOn("name",Array.CASEINSENSITIVE);
               break;
            case SORT_FIELDS[1]:
               this._viewSource.sortOn("level",Array.NUMERIC | Array.DESCENDING);
               break;
            case SORT_FIELDS[2]:
               this._viewSource.sortOn("rank");
               break;
            case SORT_FIELDS[3]:
            case SORT_FIELDS[4]:
            case SORT_FIELDS[6]:
            case SORT_FIELDS[7]:
               this._viewSource.sort(this.sortComprareFun);
               break;
            case SORT_FIELDS[5]:
               this._viewSource.sortOn("contriValue",Array.NUMERIC | Array.DESCENDING);
               break;
            case SORT_FIELDS[8]:
               this._viewSource.sortOn("weeklyContriValue",Array.NUMERIC | Array.DESCENDING);
         }
      }
      
      private function applyFenYe() : void
      {
         this._pageComponent.reset(this._viewSource.length,int(this._comboBox.selectedItem.data));
      }
      
      public function setData(param1:Object) : void
      {
         var _loc4_:SimpleItemCell = null;
         this._data = param1;
         if(!isDatReady() || !this._data)
         {
            return;
         }
         ProgressView.hideProgress(this);
         this._gongXianInfo = param1;
         this._moneyInput.text = this._gongXianInfo.contri.money + "";
         var _loc2_:Array = this._gongXianInfo.contri.items;
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_.length)
         {
            _loc4_ = this._itemCells[_loc3_];
            _loc4_.itemData = ItemFactory.createSingleItem(_loc2_[_loc3_].id);
            _loc4_.label = _loc2_[_loc3_].count + "";
            _loc3_++;
         }
         this._source = this._gongXianInfo.members;
         this.setGongXianLeafValue(FamillyManager.getInstance().gongXianLeafValue);
         this.updateList();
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
      
      override protected function onDatReady() : void
      {
         this.setData(this._data);
      }
      
      private function createButton(param1:Number, param2:Number, param3:String, param4:Function) : MButton3
      {
         var _loc5_:MButton3 = null;
         _loc5_ = new MButtonF();
         _loc5_.x = param1;
         _loc5_.y = param2;
         _loc5_.text = param3;
         addChild(_loc5_);
         _loc5_.addEventListener(MouseEvent.CLICK,param4,false,0,true);
         return _loc5_;
      }
      
      public function initView() : void
      {
         var _loc2_:SimpleItemCell = null;
         ProgressView.showProgress(this);
         this._gongXianInfo = null;
         this._moneyInput.text = " ";
         var _loc1_:int = 0;
         while(_loc1_ < this._itemCells.length)
         {
            _loc2_ = this._itemCells[_loc1_];
            _loc2_.itemData = null;
            _loc1_++;
         }
         this._list.dataProvider = new DataProvider([]);
         this._comboBox.selectedIndex = 0;
      }
      
      private function createLabel(param1:Number, param2:Number, param3:String, param4:uint) : MGlowLabel
      {
         var _loc5_:MGlowLabel = new MGlowLabel();
         _loc5_.setPosition(param1,param2);
         _loc5_.color = param4;
         _loc5_.text = param3;
         addChild(_loc5_);
         return _loc5_;
      }
      
      public function clickSanJiaoLabelHandler(param1:SanJiaoLabel) : void
      {
         this._sortField = param1.sortField;
         this._isDesending = !param1.selected;
         this.applySort();
         this.updateCurrentPage();
      }
   }
}

