package com.mxw.uifl.controls.cashShop
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.TabButtonBar;
   import com.mxw.uifl.base.events.PageEvent;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.base.utils.PageComponent;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class JiShouPanel extends Sprite
   {
      
      private var _indexEnd:int;
      
      private var loadIndex:int = 0;
      
      private var _goldValueArr:Array;
      
      private var _indexBegin:int;
      
      private var _btnTextArr:Array = [LangUtil.get("BUY_YUANBAO"),LangUtil.get("BUY_GOLD")];
      
      private var itemLabel:MLabel;
      
      private var cellsNumPerPage:int = 7;
      
      private var _listBg:Sprite;
      
      private var priceLabel:MLabel;
      
      private var _pageComponent:PageComponent;
      
      private var loadData:Array = [];
      
      private var _selectedTabBtnIndex:int;
      
      private var _itemContainer:Sprite;
      
      private var _btnBar:TabButtonBar;
      
      private var _currentPrice:int;
      
      private var _isJingBi:Boolean = false;
      
      private var cells:Array = [];
      
      private var _tabBar:TabButtonBar;
      
      private var cellsNumtotal:int;
      
      private var _tabGoldNameS:Array = [];
      
      private var _list:Array;
      
      private var _tabCashNameS:Array = [];
      
      public function JiShouPanel()
      {
         super();
         this.init();
      }
      
      private function onBtnClick(param1:Event = null) : void
      {
         switch(param1.target.selectedIndex)
         {
            case 0:
               this.setText(false);
               break;
            case 1:
               this.setText(true);
         }
      }
      
      private function init() : void
      {
         var _loc1_:MButtonF = null;
         var _loc2_:MButtonF = null;
         var _loc4_:Sprite = null;
         var _loc5_:Sprite = null;
         var _loc6_:Sprite = null;
         var _loc8_:Array = null;
         var _loc9_:Array = null;
         this._btnBar = new TabButtonBar(MButtonF,false);
         this._btnBar.x = UIConfig.BORDER_GAP;
         this._btnBar.y = 15;
         this._btnBar.dataProvider = this._btnTextArr;
         addChild(this._btnBar);
         this._btnBar.addEventListener(TabButtonBar.SELECTED_BUTTON,this.onBtnClick,false,0,true);
         this._listBg = new MPane_background();
         this._listBg.x = 65;
         this._listBg.y = 5;
         this._listBg.width = 548;
         this._listBg.height = 300;
         addChild(this._listBg);
         _loc1_ = _loc1_ = new MButtonF();
         _loc1_.width = UIConfig.btn_width_four;
         _loc1_.text = LangUtil.get("SELL_YUANBAO");
         _loc1_.x = 440;
         _loc1_.y = 8;
         addChild(_loc1_);
         _loc1_.addEventListener(MouseEvent.CLICK,this.sellCashBtnClick,false,0,true);
         _loc2_ = new MButtonF();
         _loc2_.width = UIConfig.btn_width_four;
         _loc2_.text = LangUtil.get("SELL_GOLD");
         _loc2_.x = _loc1_.x + _loc1_.width + 5;
         _loc2_.y = 8;
         addChild(_loc2_);
         _loc2_.addEventListener(MouseEvent.CLICK,this.sellGoldBtnClick,false,0,true);
         this._tabBar = new TabButtonBar(MTabButtonF);
         this._tabBar.dataProvider = this._tabCashNameS;
         addChild(this._tabBar);
         this._tabBar.x = this._listBg.x + 5;
         this._tabBar.y = this._listBg.y + 5;
         this._tabBar.addEventListener(TabButtonBar.SELECTED_BUTTON,this.onTabClick,false,0,true);
         var _loc3_:Sprite = new LineHPicF();
         _loc3_.width = this._listBg.width;
         _loc3_.y = 26;
         _loc4_ = new LineHPicF();
         _loc4_.width = this._listBg.width;
         _loc4_.y = 50;
         _loc5_ = new TableSeparatorLineF();
         _loc6_ = new TableSeparatorLineF();
         _loc5_.x = 200;
         _loc6_.x = 400;
         _loc5_.height = _loc6_.height = 24;
         _loc5_.y = _loc6_.y = _loc3_.y;
         this._listBg.addChild(_loc3_);
         this._listBg.addChild(_loc4_);
         this._listBg.addChild(_loc5_);
         this._listBg.addChild(_loc6_);
         this.itemLabel = BaseUtil.getLabel(LangUtil.get("COIN"));
         this.priceLabel = BaseUtil.getLabel(LangUtil.get("STALLUPSHELFWINDOW_SALE_PRIZE"));
         this.itemLabel.x = 80;
         this.priceLabel.x = 280;
         this.itemLabel.y = this.priceLabel.y = _loc3_.y + 2;
         this._listBg.addChild(this.itemLabel);
         this._listBg.addChild(this.priceLabel);
         this._itemContainer = new Sprite();
         this._listBg.addChild(this._itemContainer);
         this._itemContainer.y = 50;
         if(!this._pageComponent)
         {
            this._pageComponent = new PageComponent(this.cellsNumtotal,this.cellsNumPerPage,3);
            this._pageComponent.addEventListener(PageEvent.SET_PAGE,this.__setPage,false,0,true);
            this._pageComponent.x = width - this._pageComponent.width - 200;
            this._pageComponent.y = this._listBg.y + this._listBg.height + 18;
            addChild(this._pageComponent);
         }
         var _loc7_:Object = ImgUtil.getImg(ImgType.Etc,"MoneySell");
         if(_loc7_)
         {
            _loc8_ = String(_loc7_.yuanbao.select).split(",");
            this._tabCashNameS = _loc8_;
            _loc9_ = String(_loc7_.jingbi.select).split(",");
            this._goldValueArr = _loc9_;
            this._tabGoldNameS = BaseUtil.formatArr(_loc9_);
         }
      }
      
      private function __setPage(param1:PageEvent) : void
      {
         this.requestData(this._selectedTabBtnIndex,this._pageComponent.indexBegin,this._pageComponent.indexEnd);
      }
      
      public function setData(param1:int, param2:Boolean, param3:int, param4:int, param5:int, param6:Array) : void
      {
         var _loc8_:int = 0;
         var _loc9_:CashGoldCell = null;
         this._isJingBi = param2;
         this._list = param6;
         this._currentPrice = param1;
         this._indexBegin = param4;
         this.cellsNumtotal = param5;
         this.removeItemContainerChildren();
         if(param4 == 0)
         {
            this._pageComponent.reset(this.cellsNumtotal,this.cellsNumPerPage);
         }
         var _loc7_:int = param6 ? int(param6.length) : 0;
         if(this.cellsNumtotal > 0 && _loc7_ > 0)
         {
            this.loadData = param6;
            this.cells = [];
            while(_loc8_ < _loc7_)
            {
               _loc9_ = new CashGoldCell(this._isJingBi,this._indexBegin);
               _loc9_.data = this.loadData[_loc8_];
               _loc9_.height = 30;
               _loc9_.y = _loc9_.height * _loc8_;
               this._itemContainer.addChild(_loc9_);
               this.cells.push(_loc9_);
               _loc8_++;
            }
         }
      }
      
      private function removeItemContainerChildren() : void
      {
         var _loc1_:Object = null;
         this.loadIndex = 0;
         this.loadData = [];
         if(Boolean(this.cells) && this.cells.length > 0)
         {
            for each(_loc1_ in this.cells)
            {
               if(_loc1_)
               {
                  _loc1_.removeAllChild();
               }
            }
         }
         if(this._itemContainer)
         {
            BaseUtil.removeAllChild(this._itemContainer);
         }
      }
      
      private function setText(param1:Boolean) : void
      {
         this._isJingBi = param1;
         if(!this._isJingBi)
         {
            this.itemLabel.text = LangUtil.get("COIN");
            this._tabBar.dataProvider = this._tabCashNameS;
         }
         else
         {
            this.itemLabel.text = LangUtil.get("CHARACTOR_GOLD_COIN");
            this._tabBar.dataProvider = this._tabGoldNameS;
         }
         this._tabBar.selectedIndex = 0;
      }
      
      public function setFirstTab() : void
      {
         this._btnBar.selectedIndex = 0;
      }
      
      private function sellCashBtnClick(param1:MouseEvent) : void
      {
         PopUpMananger.centerWindow(new SellGoldPane(false,this._tabCashNameS,this._currentPrice),true);
      }
      
      public function requestData(param1:int, param2:int, param3:int) : void
      {
         this.removeItemContainerChildren();
         this._indexBegin = param2;
         this._indexEnd = param3;
         API.client.requestMoneySell_search(this._isJingBi,param1,param2,param3);
      }
      
      private function onTabClick(param1:Event = null) : void
      {
         this._selectedTabBtnIndex = param1.target.selectedIndex;
         this.requestData(this._selectedTabBtnIndex,0,this.cellsNumPerPage);
      }
      
      private function sellGoldBtnClick(param1:MouseEvent) : void
      {
         PopUpMananger.centerWindow(new SellGoldPane(true,this._goldValueArr,this._currentPrice),true);
      }
   }
}

