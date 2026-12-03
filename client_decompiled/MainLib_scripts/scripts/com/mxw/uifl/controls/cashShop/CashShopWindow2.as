package com.mxw.uifl.controls.cashShop
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.api.ICashShopWindow2;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MTabButton;
   import com.mxw.uifl.base.controls.MTextInput2;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.events.PageEvent;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.base.utils.PageComponent;
   import com.mxw.uifl.biguan.BuyEqpWindow;
   import com.mxw.uifl.controls.muyedazhan.MuYeDaZhanManager;
   import com.mxw.uifl.events.CashShopWindowEvent;
   import fl.containers.ScrollPane;
   import fl.controls.ScrollPolicy;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldType;
   import flash.utils.setTimeout;
   
   public class CashShopWindow2 extends MWindow implements ICashShopWindow2
   {
      
      private static const KEYWORDS_TEXT_NAME:String = "keywordsText";
      
      private var _totalNum:int;
      
      private var selectedTabBtn:MTabButton;
      
      private var buyItemData:Object;
      
      private var _indexEnd:int = 19;
      
      private var selectedShopType:int;
      
      private var _pageComponent:PageComponent;
      
      public var isOpened:Boolean;
      
      private var itemScrollPane:ScrollPane;
      
      private var cells:Array;
      
      public var cashMoneyPane:CashMoneyPane;
      
      public var jiShouPane:JiShouPanel;
      
      private var buyEqpWindow:BuyEqpWindow;
      
      private var isSearch:Boolean;
      
      private var rongYuInput:MTextInput2;
      
      private var _list:Array;
      
      private var listBg:Sprite;
      
      private var loadIndex:int;
      
      private var tabs:Array;
      
      public var bandMoneyPane:BandMoneyPane;
      
      private var searchBtn:MButton3;
      
      private var _indexBegin:int = 0;
      
      private var rongYuLable:MGlowLabel;
      
      private var itemContainer:Sprite;
      
      private var loadData:Array;
      
      private var rongYuPanel:RongYuPanel;
      
      private var liJinTabTexts:Array;
      
      private var background2:Sprite;
      
      private var menuTexts:Array;
      
      private var selectedSecondType:int;
      
      private var _search:Boolean;
      
      public var keywordsText:TextField;
      
      public function CashShopWindow2()
      {
         super();
         dats = [];
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         this.removeItemContainerChildren();
         super.onCloseBtnClick(param1);
         if(CashShopWindowEvent.dispatcher.hasEventListener(CashShopWindowEvent.BUY_FROM_LIST))
         {
            CashShopWindowEvent.dispatcher.removeEventListener(CashShopWindowEvent.BUY_FROM_LIST,this.__buyItem);
         }
      }
      
      private function setSelectedTabBtn(param1:MTabButton) : void
      {
         var _loc2_:int = 0;
         if(this.selectedTabBtn)
         {
            this.selectedTabBtn.enabled = true;
         }
         this.selectedTabBtn = param1;
         this.selectedTabBtn.enabled = false;
         this.itemContainer.visible = false;
         this.itemScrollPane.visible = false;
         this.rongYuPanel.visible = false;
         this.rongYuPanel.resetScrollPanePosition();
         this.jiShouPane.visible = false;
         if(param1.text == LangUtil.get("CASHSHOP_RONGYU"))
         {
            this.rongYuPanel.visible = true;
            this.rongYuPanel.setData();
         }
         else if(param1.text == LangUtil.get("JISHOU_CASHSHOP"))
         {
            this.jiShouPane.visible = true;
            this.jiShouPane.setFirstTab();
         }
         else
         {
            this.itemContainer.visible = true;
            this.itemScrollPane.visible = true;
            _loc2_ = this.liJinTabTexts.indexOf(param1.text);
            if(_loc2_ == -1)
            {
               this.cashMoneyPane.visible = true;
               this.bandMoneyPane.visible = false;
               this.selectedShopType = CashShopFactory.SHOP_TYPE_CASH;
               this.selectedSecondType = this.tabs.indexOf(param1);
            }
            else
            {
               this.cashMoneyPane.visible = false;
               this.bandMoneyPane.visible = true;
               this.selectedShopType = CashShopFactory.SHOP_TYPE_BAND;
               this.selectedSecondType = _loc2_;
            }
            this.removePageContainer();
            this.requestData(0,19);
         }
      }
      
      public function init(param1:int = 0) : void
      {
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:MTabButton = null;
         this.isSearch = false;
         var _loc2_:Object = ImgUtil.getImg(ImgType.String_,"ShangCheng");
         if(_loc2_)
         {
            _loc3_ = _loc2_.yuanbao;
            this.menuTexts = [];
            this.liJinTabTexts = [];
            _loc4_ = 0;
            _loc4_ = 0;
            while(_loc4_ < 20)
            {
               if(!_loc3_.hasOwnProperty("tab" + _loc4_))
               {
                  break;
               }
               this.menuTexts.push(String(_loc3_["tab" + _loc4_]));
               _loc4_++;
            }
            if(this.menuTexts.indexOf(LangUtil.get("CASHSHOP_RONGYU")) == -1)
            {
               this.menuTexts.push(LangUtil.get("CASHSHOP_RONGYU"));
            }
            this.tabs = [];
            _loc5_ = int(this.menuTexts.length);
            _loc6_ = 16;
            _loc4_ = 0;
            while(_loc4_ < _loc5_)
            {
               _loc7_ = new MTabButtonF();
               _loc7_.isScale9Grid = false;
               _loc7_.width = UIConfig.btn_width_three;
               _loc7_.text = this.menuTexts[_loc4_];
               _loc7_.x = _loc6_;
               _loc7_.y = 44;
               _loc7_.addEventListener(MouseEvent.CLICK,this.__onTabClick,false,0,true);
               addChild(_loc7_);
               this.tabs.push(_loc7_);
               _loc6_ += _loc7_.width + 1;
               _loc4_++;
            }
         }
         this.itemContainer = new Sprite();
         this.itemScrollPane = new ScrollPane();
         this.itemScrollPane.x = 3;
         this.itemScrollPane.y = 2;
         this.itemScrollPane.width = this.listBg.width - 10;
         this.itemScrollPane.height = 308;
         this.itemScrollPane.horizontalScrollPolicy = ScrollPolicy.OFF;
         this.itemScrollPane.verticalScrollPolicy = ScrollPolicy.ON;
         this.itemScrollPane.source = this.itemContainer;
         this.listBg.addChild(this.itemScrollPane);
         if(Boolean(this.tabs) && this.tabs.length > 0)
         {
            this.setSelectedTabBtn(this.tabs[param1]);
         }
         CashShopWindowEvent.dispatcher.addEventListener(CashShopWindowEvent.BUY_FROM_LIST,this.__buyItem,false,0,true);
         addEventListener(MouseEvent.CLICK,this.__resetKeywordsFocus,false,0,true);
      }
      
      private function __resetKeywordsFocus(param1:MouseEvent) : void
      {
         if(param1.target == this.keywordsText)
         {
            this.keywordsText.text = "";
         }
         else if(param1.target != this.searchBtn)
         {
            this.keywordsText.text = CN.CASH_SHOP_INPUT_KEYWORDS;
         }
      }
      
      override public function initWindow() : void
      {
         this.newBackground();
         this.updateCashAndPoints(API.dataCenter.cashMoney);
         this.updateBandMoney(API.dataCenter.bandMoney);
         this.updateRongYu(MuYeDaZhanManager.getInstance().famePoint);
      }
      
      override public function get height() : Number
      {
         return 423;
      }
      
      private function __setPage(param1:PageEvent) : void
      {
         this.requestData(this._pageComponent.indexBegin,this._pageComponent.indexEnd);
      }
      
      private function setData(param1:int, param2:Array, param3:Boolean) : void
      {
         this._totalNum = param1;
         this._list = param2;
         this._search = param3;
         if(!isDatReady())
         {
            return;
         }
         var _loc4_:int = param2 ? int(param2.length) : 0;
         if(param1 > 0 && _loc4_ > 0)
         {
            this.isSearch = param3;
            if(!this._pageComponent)
            {
               this._pageComponent = new PageComponent(param1,20,3);
               this._pageComponent.addEventListener(PageEvent.SET_PAGE,this.__setPage,false,0,true);
               if(this.selectedShopType == CashShopFactory.SHOP_TYPE_CASH)
               {
                  this._pageComponent.x = (this.width - this._pageComponent.width >> 1) + 40;
               }
               else
               {
                  this._pageComponent.x = this.width - this._pageComponent.width - 33;
               }
               this._pageComponent.y = this.cashMoneyPane.y + 1;
            }
            this.removeItemContainerChildren();
            this.loadData = this.formatData(param2);
            setTimeout(this.delayLoadData,50);
         }
      }
      
      private function formatData(param1:Array) : Array
      {
         var _loc2_:Object = null;
         for each(_loc2_ in param1)
         {
            _loc2_.moneyType = this.selectedShopType;
         }
         return param1;
      }
      
      override protected function onDatReady() : void
      {
         this.setData(this._totalNum,this._list,this._search);
      }
      
      private function delayLoadData() : void
      {
         addEventListener(Event.ENTER_FRAME,this.onEnterFrameLoadData);
      }
      
      public function updateCashAndPoints(param1:int) : void
      {
         this.cashMoneyPane.cashMoneyText.text = BaseUtil.formatNumber(param1);
      }
      
      private function hideRongYuShop() : void
      {
         this.rongYuPanel.visible = this.rongYuLable.visible = this.rongYuInput.visible = false;
      }
      
      public function setSearchData(param1:int, param2:Array) : void
      {
         if(!param2 || param2.length == 0)
         {
            API.ui.addNotice(CN.CASH_SHOP_SEARCH_NO_ITEMS);
         }
         else
         {
            this.setData(param1,param2,true);
         }
      }
      
      public function requestCashMoney() : void
      {
         var _loc1_:CashShopWindowEvent = new CashShopWindowEvent(CashShopWindowEvent.BT_CHECK);
         EventManager.dispatchEvent(_loc1_);
      }
      
      private function onEnterFrameLoadData(param1:Event) : void
      {
         var _loc2_:CashItemCell = null;
         if(this.loadIndex >= this.loadData.length)
         {
            removeEventListener(Event.ENTER_FRAME,this.onEnterFrameLoadData);
            this.resetScrollPanePosition();
            this.loadIndex = 0;
            this.loadData = [];
         }
         else
         {
            this.cells = [];
            _loc2_ = new CashItemCell();
            _loc2_.data = this.loadData[this.loadIndex];
            _loc2_.y = _loc2_.height * this.loadIndex;
            this.itemContainer.addChild(_loc2_);
            this.cells.push(_loc2_);
            ++this.loadIndex;
         }
      }
      
      public function __search(param1:MouseEvent = null) : void
      {
         if(this.keywordsText.text.length > 0 && this.keywordsText.text != CN.CASH_SHOP_INPUT_KEYWORDS)
         {
            this.isSearch = true;
            this.setSelectedTabBtn(this.tabs[0]);
         }
         else
         {
            API.ui.addNotice(CN.CASH_SHOP_INPUT_KEYWORDS);
         }
      }
      
      public function updateRongYu(param1:int) : void
      {
         this.rongYuInput.text = BaseUtil.formatNumber(param1);
      }
      
      private function removePageContainer() : void
      {
         if(this._pageComponent)
         {
            this._pageComponent.destroy();
            this._pageComponent = null;
         }
      }
      
      private function removeItemContainerChildren() : void
      {
         var _loc1_:CashItemCell = null;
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
         if(this.itemContainer)
         {
            BaseUtil.removeAllChild(this.itemContainer);
         }
      }
      
      public function updateBandMoney(param1:int) : void
      {
         this.cashMoneyPane.bandMoneyText.text = BaseUtil.formatNumber(param1);
      }
      
      override public function get width() : Number
      {
         return 610;
      }
      
      public function resetScrollPanePosition() : void
      {
         if(this.itemScrollPane)
         {
            this.itemScrollPane.update();
            this.itemScrollPane.verticalScrollPosition = 0;
         }
      }
      
      private function __onTabClick(param1:MouseEvent) : void
      {
         removeEventListener(Event.ENTER_FRAME,this.onEnterFrameLoadData);
         this.removeItemContainerChildren();
         this.loadIndex = 0;
         this.loadData = [];
         this.isSearch = false;
         this.setSelectedTabBtn(param1.currentTarget as MTabButton);
      }
      
      public function setCashShopBodyData(param1:int, param2:Array) : void
      {
         this.setData(param1,param2,false);
      }
      
      private function __buyItem(param1:CashShopWindowEvent) : void
      {
         this.buyItemData = param1.data;
         this.buyEqpWindow = new BuyEqpWindow();
         this.buyEqpWindow.setData(param1.data);
         this.buyEqpWindow.setLocationCenter();
         PopUpMananger.centerWindow(this.buyEqpWindow,true);
      }
      
      public function selectedTabBtnJiehun() : void
      {
         this.loadIndex = 0;
         this.loadData = [];
         this.isSearch = false;
         this.setSelectedTabBtn(this.tabs[5]);
      }
      
      private function requestData(param1:int, param2:int) : void
      {
         this.removeItemContainerChildren();
         this._indexBegin = param1;
         this._indexEnd = param2;
         if(this.isSearch)
         {
            this.dispatchSearchEvent();
         }
         else
         {
            this.dispatchCashShopEvent();
         }
      }
      
      public function requestFristTabData() : void
      {
         this.dispatchCashShopEvent();
      }
      
      private function newBackground() : void
      {
         var _loc1_:Sprite = null;
         background = new MWindow_background();
         background.width = 640;
         background.height = 420;
         addChild(background);
         titleTextField = new TextField();
         addChild(titleTextField);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         this.background2 = new MYellow_background();
         this.background2.x = 6;
         this.background2.y = 38;
         this.background2.width = background.width - 12;
         this.background2.height = 377;
         addChild(this.background2);
         this.listBg = new MPane_background();
         this.listBg.x = 11;
         this.listBg.y = 64;
         this.listBg.width = this.background2.width - 10;
         this.listBg.height = 312;
         addChild(this.listBg);
         _loc1_ = new MTextInput_background();
         _loc1_.x = 470;
         _loc1_.y = 42;
         _loc1_.width = 100;
         _loc1_.height = 22;
         addChild(_loc1_);
         this.cashMoneyPane = new CashMoneyPane();
         this.cashMoneyPane.x = 17;
         this.cashMoneyPane.y = 385;
         addChild(this.cashMoneyPane);
         this.bandMoneyPane = new BandMoneyPane();
         this.bandMoneyPane.x = 17;
         this.bandMoneyPane.y = 385;
         this.bandMoneyPane.visible = false;
         addChild(this.bandMoneyPane);
         this.rongYuLable = new MGlowLabel();
         this.rongYuLable.text = LangUtil.get("CASHSHOP_RONGYU_JIFEN");
         this.rongYuLable.adjustContent = false;
         this.rongYuLable.color = UIConfig.UI_WHITE;
         this.rongYuLable.setSize(83,25);
         this.rongYuLable.align = "right";
         this.rongYuLable.setPosition(238,387);
         addChild(this.rongYuLable);
         this.rongYuInput = new MTextInput2();
         this.rongYuInput.enableInput = false;
         this.rongYuInput.align = "right";
         this.rongYuInput.y = 385;
         this.rongYuInput.x = this.rongYuLable.x + this.rongYuLable.width;
         this.rongYuInput.width = 120;
         this.rongYuInput.text = "";
         addChild(this.rongYuInput);
         this.keywordsText = new TextField();
         this.keywordsText.width = 94;
         this.keywordsText.height = 18;
         this.keywordsText.x = 473;
         this.keywordsText.y = 45;
         this.keywordsText.htmlText = CN.CASH_SHOP_INPUT_KEYWORDS;
         this.keywordsText.textColor = UIConfig.UI_WHITE;
         this.keywordsText.mouseEnabled = this.keywordsText.selectable = true;
         this.keywordsText.type = TextFieldType.INPUT;
         addChild(this.keywordsText);
         this.searchBtn = new MButtonF();
         this.searchBtn.x = 572;
         this.searchBtn.y = 42;
         this.searchBtn.width = UIConfig.btn_width_two;
         this.searchBtn.text = CN.TROOP_SEARCH_BTN;
         this.searchBtn.isScale9Grid = false;
         this.searchBtn.addEventListener(MouseEvent.CLICK,this.__search,false,0,true);
         addChild(this.searchBtn);
         this.jiShouPane = new JiShouPanel();
         this.jiShouPane.x = 11;
         this.jiShouPane.y = 64;
         addChild(this.jiShouPane);
         this.jiShouPane.visible = false;
         this.rongYuPanel = new RongYuPanel();
         this.rongYuPanel.x = 11;
         this.rongYuPanel.y = 64;
         addChild(this.rongYuPanel);
         this.rongYuPanel.visible = false;
         title = CN.CASH_SHOP;
      }
      
      private function dispatchCashShopEvent() : void
      {
         var _loc1_:CashShopWindowEvent = new CashShopWindowEvent(CashShopWindowEvent.REQUEST_ITEM_LIST);
         _loc1_.shopType = this.selectedShopType;
         _loc1_.categoryId = this.selectedSecondType;
         _loc1_.indexBegin = this._indexBegin;
         _loc1_.indexEnd = this._indexEnd;
         EventManager.dispatchEvent(_loc1_);
      }
      
      private function dispatchSearchEvent() : void
      {
         var _loc1_:CashShopWindowEvent = new CashShopWindowEvent(CashShopWindowEvent.REQUEST_SEARCH);
         _loc1_.shopType = this.selectedShopType;
         _loc1_.name = this.keywordsText.text;
         _loc1_.indexBegin = this._indexBegin;
         _loc1_.indexEnd = this._indexEnd;
         EventManager.dispatchEvent(_loc1_);
      }
      
      public function updateGoodInfo(param1:int, param2:Object) : void
      {
      }
   }
}

