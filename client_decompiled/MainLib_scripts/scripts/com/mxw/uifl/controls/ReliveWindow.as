package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.Style;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import com.mxw.uifl.controls.muyedazhan.MuYeDaZhanManager;
   import com.mxw.uifl.events.CashShopWindowEvent;
   import com.mxw.uifl.events.ReliveEvent;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.text.TextField;
   import flash.utils.Timer;
   
   public class ReliveWindow extends UIWindow
   {
      
      private static var _reliveWindow:ReliveWindow;
      
      private var _timer:Timer;
      
      private var _originLiveBtn:MButton3;
      
      private var _leftTime:int;
      
      private var _buyBtn:MButton3;
      
      private var _contentStr:String = "";
      
      private var _reliveInfo:Object;
      
      private var _image:SimpleItemCell;
      
      private var _contentField:TextField;
      
      private var _needItemCnt:int;
      
      private var _backLiveBtn:MButton3;
      
      public function ReliveWindow()
      {
         super(300,166,true);
      }
      
      public static function showReliveWindow(param1:int, param2:int) : void
      {
         if(_reliveWindow)
         {
            _reliveWindow.onCloseBtnClick(null);
            _reliveWindow = null;
         }
         _reliveWindow = new ReliveWindow();
         _reliveWindow._leftTime = param1;
         _reliveWindow._needItemCnt = param2;
         API.ui.content.setDOShow2(_reliveWindow,true);
         _reliveWindow.setLocationCenter();
         _reliveWindow.canOriginLive();
         _reliveWindow.startTimer();
      }
      
      public static function getWindow() : ReliveWindow
      {
         return _reliveWindow;
      }
      
      private function startTimer() : void
      {
         if(!this._reliveInfo)
         {
            return;
         }
         this._contentStr = this._reliveInfo.desc;
         var _loc1_:RegExp = /\[autolevel\]/g;
         this._contentStr = this._contentStr.replace(_loc1_,this._reliveInfo.autolevel + "");
         _loc1_ = /\[itemname\]/g;
         this._contentStr = this._contentStr.replace(_loc1_,StringTool.getItemString(this._reliveInfo.itemid));
         _loc1_ = /\[item\]/g;
         this._contentStr = this._contentStr.replace(_loc1_,"<font color=\'#00ff00\'>【" + (this._needItemCnt < 1 ? 0 : this._needItemCnt) + "】</font>");
         _loc1_ = /\\n/g;
         this._contentStr = this._contentStr.replace(_loc1_,"<br/>");
         this._contentStr = CN.replaceString(CN.FU_HUO_SECOND,this._contentStr);
         this._contentField.htmlText = this._contentStr.replace("*",this._leftTime + "");
         this._contentField.height = this._contentField.textHeight + 6;
         if(this._image.itemData == null)
         {
            this._image.itemData = ItemFactory.createSingleItem(this._reliveInfo.itemid);
         }
         this._image.label = API.dataCenter.isBagExistItem(this._reliveInfo.itemid) + "";
         this._timer = new Timer(1000);
         this._timer.addEventListener(TimerEvent.TIMER,this.timerHandler);
         this._timer.start();
      }
      
      private function timerHandler(param1:TimerEvent) : void
      {
         --this._leftTime;
         if(this._leftTime <= 0)
         {
            this.onCloseBtnClick(null);
            this.backLiveHandler(null);
         }
         else
         {
            this._contentField.htmlText = this._contentStr.replace("*",this._leftTime + "");
         }
      }
      
      private function buyItemHandler(param1:MouseEvent) : void
      {
         var _loc2_:CashShopWindowEvent = new CashShopWindowEvent(CashShopWindowEvent.REQUEST_CASH_ITEM_INFO);
         _loc2_.id = this._reliveInfo.itemid;
         EventManager.dispatchEvent(_loc2_);
      }
      
      private function itemDataChangeHandler(param1:Event) : void
      {
         this.canOriginLive();
         if(this._reliveInfo)
         {
            this._image.label = API.dataCenter.isBagExistItem(this._reliveInfo.itemid) + "";
         }
      }
      
      private function backLiveHandler(param1:MouseEvent) : void
      {
         this.onCloseBtnClick(null);
         var _loc2_:ReliveEvent = new ReliveEvent(ReliveEvent.BACK_RELIVE);
         EventManager.dispatchEvent(_loc2_);
      }
      
      public function canOriginLive() : Boolean
      {
         this._reliveInfo = StringTool.getReviveInfo();
         var _loc1_:int = int(API.dataCenter.isBagExistItem(this._reliveInfo.itemid));
         this._image.filters = _loc1_ > 0 ? null : Style.getDisableFilter();
         if(this._needItemCnt == -1)
         {
            this._backLiveBtn.x = (_width - this._backLiveBtn.width) / 2;
            this._originLiveBtn.visible = false;
         }
         else
         {
            this._backLiveBtn.x = this._originLiveBtn.x + this._originLiveBtn.x + this._originLiveBtn.width;
            this._originLiveBtn.visible = true;
         }
         if(_loc1_ > 0 || API.dataCenter.stats && API.dataCenter.stats.level < this._reliveInfo.autolevel)
         {
            this._originLiveBtn.enabled = true;
            return true;
         }
         this._originLiveBtn.enabled = false;
         return false;
      }
      
      private function updateBackLiveBtn() : void
      {
         if(MuYeDaZhanManager.getInstance().isInMuYeDaZhan)
         {
            this._backLiveBtn.width = UIConfig.btn_width_five;
            this._backLiveBtn.text = LangUtil.get("MUYEBATTLE_DIE_BTN");
         }
         else
         {
            this._backLiveBtn.text = CN.BACK_RELIVE_TITLE;
         }
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         super.onCloseBtnClick(param1);
         if(this._timer)
         {
            this._timer.removeEventListener(TimerEvent.TIMER,this.timerHandler);
            this._timer.stop();
            this._timer = null;
         }
         EventManager.removeEventListener(EventManager.ITEM_DATAS_CHANGED,this.itemDataChangeHandler);
         _reliveWindow = null;
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         isRespondESCKey = false;
         title = CN.FU_HUO;
         closeBtn.visible = false;
         this._image = new SimpleItemCell();
         this._image.x = _contentBg.x + UIConfig.CONTENT_GAP;
         this._image.y = _contentBg.y + UIConfig.CONTENT_GAP;
         addChild(this._image);
         this._buyBtn = new MButtonF();
         this._buyBtn.isScale9Grid = true;
         this._buyBtn.text = CN.SHOP_BUY;
         this._buyBtn.x = this._image.x + 2;
         this._buyBtn.y = this._image.y + this._image.height + 2;
         addChild(this._buyBtn);
         this._buyBtn.addEventListener(MouseEvent.CLICK,this.buyItemHandler,false,0,true);
         this._contentField = new TextField();
         this._contentField.wordWrap = true;
         this._contentField.multiline = true;
         this._contentField.selectable = false;
         this._contentField.x = this._image.x + this._image.width + 15;
         this._contentField.y = this._image.y;
         this._contentField.width = _contentBg.width - UIConfig.CONTENT_GAP * 2 - this._image.width - 15;
         addChild(this._contentField);
         this._contentField.filters = BaseUtil.getGlowFilter();
         this._originLiveBtn = new MButtonF();
         this._originLiveBtn.isScale9Grid = true;
         this._originLiveBtn.text = CN.RELIVE_TITLE;
         addChild(this._originLiveBtn);
         this._backLiveBtn = new MButtonF();
         this._backLiveBtn.isScale9Grid = true;
         this._backLiveBtn.text = CN.BACK_RELIVE_TITLE;
         addChild(this._backLiveBtn);
         this._originLiveBtn.x = Math.round((_width - this._originLiveBtn.width - this._backLiveBtn.width) / 3);
         this._backLiveBtn.y = this._originLiveBtn.y = _height - UIConfig.BORDER_GAP - this._originLiveBtn.height;
         this._originLiveBtn.addEventListener(MouseEvent.CLICK,this.originLiveHandler,false,0,true);
         this._backLiveBtn.addEventListener(MouseEvent.CLICK,this.backLiveHandler,false,0,true);
         EventManager.addEventListener(EventManager.ITEM_DATAS_CHANGED,this.itemDataChangeHandler);
         this.updateBackLiveBtn();
      }
      
      public function originLiveHandler(param1:MouseEvent) : void
      {
         var _loc2_:ReliveEvent = null;
         if(this.canOriginLive())
         {
            this.onCloseBtnClick(null);
            _loc2_ = new ReliveEvent(ReliveEvent.ORIGIN_RELIVE);
            _loc2_.itemId = this._reliveInfo.itemid;
            EventManager.dispatchEvent(_loc2_);
         }
      }
   }
}

