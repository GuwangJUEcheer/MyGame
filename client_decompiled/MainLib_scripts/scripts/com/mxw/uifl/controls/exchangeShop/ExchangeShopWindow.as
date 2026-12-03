package com.mxw.uifl.controls.exchangeShop
{
   import com.mxw.common.tools.LangUtil;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.utils.BaseLoading;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.utils.TraceUtil;
   import fl.containers.ScrollPane;
   import fl.controls.ScrollPolicy;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.geom.Point;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   
   public class ExchangeShopWindow extends UIWindow
   {
      
      public static const colCount:int = 5;
      
      public static const hgap:int = 5;
      
      public static const vgap:int = 6;
      
      private var background2:Sprite;
      
      private var background3:Sprite;
      
      private var itemScrollPane:ScrollPane;
      
      private var loadIndex:int;
      
      private var cells:Array;
      
      private var _line:Sprite;
      
      private var itemNameTf:TextField;
      
      private var remainGrossTf:TextField;
      
      private var countTf:TextField;
      
      private var textFieldSay:TextField;
      
      private var remainTimeTf:TextField;
      
      private var itemContainer:Sprite;
      
      private var needMaterialTf:TextField;
      
      private var loadData:Array;
      
      private var isClearTime:int = -1;
      
      private var newCellY:int;
      
      public function ExchangeShopWindow()
      {
         super(720,540);
         this.createUi();
      }
      
      public function updateNeedMaterial() : void
      {
         var _loc3_:ExchageShopWindowCell = null;
         var _loc1_:int = int(this.cells.length);
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            _loc3_ = this.cells[_loc2_] as ExchageShopWindowCell;
            _loc3_.updateNeedMaterialinfo();
            _loc2_++;
         }
      }
      
      private function onEnterFrameLoadData(param1:Event) : void
      {
         var _loc2_:ExchageShopWindowCell = null;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         if(this.loadIndex >= this.loadData.length)
         {
            removeEventListener(Event.ENTER_FRAME,this.onEnterFrameLoadData);
            this.resetScrollPanePosition();
            this.loadIndex = 0;
            this.loadData = [];
         }
         else
         {
            _loc2_ = new ExchageShopWindowCell();
            _loc3_ = this.loadIndex % colCount;
            _loc4_ = int(this.loadIndex / colCount);
            _loc2_.x = 2 + _loc3_ * (ExchageShopWindowCell.cellWidth + hgap);
            _loc2_.y = 4 + _loc4_ * (ExchageShopWindowCell.cellHeight + vgap);
            _loc2_.setCellValue(this.loadData[this.loadIndex]);
            this.itemContainer.addChild(_loc2_);
            this.cells.push(_loc2_);
            ++this.loadIndex;
            TraceUtil.debugTrace("loadIndex == " + this.loadIndex);
            this.newCellY = _loc2_.y + _loc2_.height;
         }
      }
      
      private function resetScrollPanePosition() : void
      {
         if(this.itemScrollPane)
         {
            this.itemScrollPane.verticalScrollPosition = 0;
            this.itemScrollPane.update();
         }
      }
      
      private function createTf(param1:TextField, param2:int, param3:int, param4:int, param5:int, param6:String, param7:Boolean = true) : void
      {
         param1.x = param2;
         param1.y = param3;
         param1.width = param4;
         param1.height = param5;
         param1.htmlText = param6;
         if(param7)
         {
            param1.textColor = 16777215;
         }
         param1.selectable = param1.mouseEnabled = false;
         param1.autoSize = TextFieldAutoSize.LEFT;
         param1.filters = BaseUtil.getGlowFilter();
         addChild(param1);
      }
      
      private function delayLoadData() : void
      {
         addEventListener(Event.ENTER_FRAME,this.onEnterFrameLoadData);
      }
      
      public function updateIteminfo(param1:int, param2:int, param3:int) : void
      {
         var _loc6_:ExchageShopWindowCell = null;
         var _loc7_:Object = null;
         var _loc4_:int = int(this.cells.length);
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_)
         {
            _loc6_ = this.cells[_loc5_] as ExchageShopWindowCell;
            _loc7_ = _loc6_.getCellValue();
            if(_loc7_.sn == param1)
            {
               _loc6_.updateIteminfo(param2,param3);
            }
            _loc5_++;
         }
      }
      
      public function setData(param1:Array) : void
      {
         BaseLoading.hideLoading(this);
         this.loadData = param1;
         this.cells = [];
         if(this.isClearTime != -1)
         {
            clearTimeout(this.isClearTime);
            this.isClearTime = -1;
         }
         this.isClearTime = setTimeout(this.delayLoadData,50);
      }
      
      private function createUi() : void
      {
         this.loadData = [];
         this.background2 = new MYellow_background();
         this.background2.x = 6;
         this.background2.y = 39;
         this.background2.width = background.width - 12;
         this.background2.height = background.height - 44;
         addChild(this.background2);
         this.background3 = new MPane_background();
         this.background3.x = 11;
         this.background3.y = 65;
         this.background3.width = this.background2.width - 10;
         this.background3.height = this.background2.height - 30;
         addChild(this.background3);
         BaseLoading.showLoading(this,this.background3.width,this.background3.height,new Point(this.background3.x,this.background3.y));
         this.textFieldSay = new TextField();
         var _loc1_:String = LangUtil.get("EXCHANGE_SHOP_WINDOW_SAY");
         this.createTf(this.textFieldSay,this.background3.x,this.background2.y + 4,this.background3.width,18,_loc1_,false);
         this.itemContainer = new Sprite();
         this.itemScrollPane = new ScrollPane();
         this.itemScrollPane.x = 3;
         this.itemScrollPane.y = 4;
         this.itemScrollPane.width = this.background3.width - 10;
         this.itemScrollPane.height = this.background3.height - 8;
         this.itemScrollPane.verticalScrollPolicy = ScrollPolicy.ON;
         this.itemScrollPane.horizontalScrollPolicy = ScrollPolicy.OFF;
         this.itemScrollPane.source = this.itemContainer;
         this.background3.addChild(this.itemScrollPane);
         title = LangUtil.get("EXCHANGE_SHOP_WINDOW_TITLE");
      }
   }
}

