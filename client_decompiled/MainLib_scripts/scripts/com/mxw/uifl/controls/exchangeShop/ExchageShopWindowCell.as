package com.mxw.uifl.controls.exchangeShop
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.tips.MToolTipTextWithTitle;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.cell.ItemWindowCell;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.utils.Timer;
   
   public class ExchageShopWindowCell extends Sprite
   {
      
      public static const rowCount:int = 3;
      
      public static const cellWidth:int = 130;
      
      public static const cellHeight:int = 200;
      
      private var _point:int = 65;
      
      private var vgap:int = 1;
      
      private var data:Object;
      
      private var remainTimeTf:TextField;
      
      private var itemIcon:ItemWindowCell;
      
      private var itemContainer:Sprite;
      
      private var exchageBtn:MButton3;
      
      private var needMaterialArr:Array;
      
      private var _height:int = 200;
      
      private var remainGrossTf:TextField;
      
      private var _timer:Timer;
      
      private var cells:Array;
      
      private var _line:Sprite;
      
      private var countTf:TextField;
      
      private var _boolean:Boolean = false;
      
      private var hgap:int = 1;
      
      private var leftTime:int;
      
      private var targetTitleTf:TextField;
      
      private var materialTitleTf:TextField;
      
      private var infoIcon:Sprite;
      
      private var infoTooltip:MToolTipTextWithTitle;
      
      public function ExchageShopWindowCell()
      {
         super();
         this.createUi();
      }
      
      private function setIcon() : void
      {
         var _loc1_:ItemData = ItemFactory.createSingleItem(this.data.targetItemid);
         _loc1_.count = this.data.targetQuantity;
         _loc1_.canTrade = !this.data.targetBind;
         this.itemIcon.setCellValue(_loc1_);
         this.itemIcon.setDataCount(this.data.targetQuantity);
      }
      
      private function get isNeedItme() : Boolean
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc1_:Boolean = true;
         var _loc2_:int = 0;
         while(_loc2_ < this.needMaterialArr.length)
         {
            _loc3_ = int(this.needMaterialArr[_loc2_].count);
            _loc4_ = int(this.needMaterialArr[_loc2_].itemid);
            if(API.dataCenter.isBagExistItem(_loc4_) < _loc3_)
            {
               _loc1_ = false;
            }
            _loc2_++;
         }
         return _loc1_;
      }
      
      private function removeItemContainer() : void
      {
         var _loc1_:DisplayObject = null;
         while(this.itemContainer.numChildren > 0)
         {
            _loc1_ = this.itemContainer.getChildAt(0);
            this.itemContainer.removeChild(_loc1_);
            _loc1_ = null;
         }
      }
      
      private function createTf(param1:TextField, param2:int, param3:int, param4:int, param5:int, param6:uint = 0, param7:String = "") : void
      {
         param1.x = param2;
         param1.y = param3;
         param1.width = param4;
         param1.height = param5;
         param1.selectable = param1.mouseEnabled = false;
         param1.filters = BaseUtil.getGlowFilter();
         if(param6 != 0)
         {
            param1.textColor = param6;
         }
         param1.htmlText = param7;
         addChild(param1);
      }
      
      private function doLayout() : void
      {
         this._height = cellHeight;
         this.targetTitleTf.x = (cellWidth - this.targetTitleTf.width) / 2;
         this.itemIcon.x = (cellWidth - this.itemIcon.width) / 2;
         this.itemIcon.y = 22;
         this.materialTitleTf.x = (cellWidth - this.materialTitleTf.width) / 2;
         this.itemContainer.x = (cellWidth - this.itemContainer.width) / 2;
         this.itemContainer.y = 84;
         this.exchageBtn.x = (cellWidth - this.exchageBtn.width) / 2;
      }
      
      private function drawBorder() : void
      {
         graphics.clear();
         graphics.lineStyle(1,4671303,1);
         graphics.beginFill(2104866,0.35);
         graphics.drawRoundRect(0,0,cellWidth,cellHeight,6,6);
         graphics.endFill();
      }
      
      private function setExchageBtnEnabled() : void
      {
         if(this.data.singleCountLimit <= this.data.singleExchanged && this.data.singleCountLimit != 0)
         {
            this.exchageBtn.enabled = false;
            this.exchageBtn.text = LangUtil.get("EXCHANGE_SHOP_CELL_WINDOW_BTN_TEXT_2");
         }
         else
         {
            this.exchageBtn.enabled = true;
            this.exchageBtn.text = LangUtil.get("EXCHANGE_SHOP_CELL_WINDOW_BTN_TEXT");
         }
         if(this._boolean)
         {
            this.exchageBtn.enabled = false;
            this.exchageBtn.text = LangUtil.get("EXCHANGE_SHOP_CELL_WINDOW_BTN_TEXT_2");
         }
         if(this.exchageBtn.enabled && this.needMaterialArr && this.needMaterialArr.length > 0 && !this.isNeedItme)
         {
            this.exchageBtn.enabled = false;
         }
      }
      
      private function updateMaterialTitleColor() : void
      {
         if(!this.materialTitleTf)
         {
            return;
         }
         if(!this.needMaterialArr || this.needMaterialArr.length == 0)
         {
            this.materialTitleTf.textColor = 16777215;
            return;
         }
         this.materialTitleTf.textColor = this.isNeedItme ? UIConfig.UI_GREEN : 16777215;
      }
      
      override public function get height() : Number
      {
         return this._height;
      }
      
      private function createUi() : void
      {
         this.drawBorder();
         this.needMaterialArr = [];
         this.targetTitleTf = new TextField();
         this.targetTitleTf.textColor = 16777215;
         this.targetTitleTf.autoSize = TextFieldAutoSize.CENTER;
         this.createTf(this.targetTitleTf,0,4,cellWidth,16,16777215,LangUtil.get("EXCHANGE_SHOP_WINDOW_EXCHANGE_ITME"));
         this.itemIcon = new ItemWindowCell();
         this.itemIcon.x = 45;
         this.itemIcon.y = 22;
         addChild(this.itemIcon);
         this.materialTitleTf = new TextField();
         this.materialTitleTf.textColor = 16777215;
         this.materialTitleTf.autoSize = TextFieldAutoSize.CENTER;
         this.createTf(this.materialTitleTf,0,66,cellWidth,16,16777215,LangUtil.get("EXCHANGE_SHOP_WINDOW_NEED_MATERIA"));
         this.remainTimeTf = new TextField();
         this.remainTimeTf.textColor = UIConfig.UI_GREEN;
         this.remainTimeTf.autoSize = TextFieldAutoSize.CENTER;
         this.createTf(this.remainTimeTf,0,0,cellWidth,18,0,"");
         this.remainTimeTf.visible = false;
         this.remainGrossTf = new TextField();
         this.remainGrossTf.textColor = UIConfig.UI_GREEN;
         this.remainGrossTf.autoSize = TextFieldAutoSize.CENTER;
         this.createTf(this.remainGrossTf,0,0,cellWidth,18,0,"");
         this.remainGrossTf.visible = false;
         this.countTf = new TextField();
         this.countTf.textColor = UIConfig.UI_GREEN;
         this.countTf.autoSize = TextFieldAutoSize.CENTER;
         this.createTf(this.countTf,0,0,cellWidth,18,0,"");
         this.countTf.visible = false;
         this.exchageBtn = new MButtonF();
         this.exchageBtn.isScale9Grid = true;
         this.exchageBtn.isDelay = true;
         this.exchageBtn.width = 80;
         this.exchageBtn.height = 22;
         this.exchageBtn.x = (cellWidth - 80) / 2;
         this.exchageBtn.y = 170;
         this.exchageBtn.text = LangUtil.get("EXCHANGE_SHOP_CELL_WINDOW_BTN_TEXT");
         this.exchageBtn.addEventListener(MouseEvent.CLICK,this.onClickExchageBtn,false,0,true);
         addChild(this.exchageBtn);
         this._line = new LineHPicF();
         this._line.x = 0;
         this._line.y = 0;
         this._line.width = 2;
         this._line.height = 2;
         this._line.visible = false;
         addChild(this._line);
         this.itemContainer = new Sprite();
         this.itemContainer.x = this._point;
         this.itemContainer.y = 84;
         addChild(this.itemContainer);
         this.createInfoIcon();
      }
      
      private function createInfoIcon() : void
      {
         this.infoIcon = new Sprite();
         this.infoIcon.graphics.lineStyle(1,16777215,0.85);
         this.infoIcon.graphics.beginFill(3368601,1);
         this.infoIcon.graphics.drawCircle(7,7,7);
         this.infoIcon.graphics.endFill();
         var _loc1_:TextField = new TextField();
         _loc1_.text = "i";
         _loc1_.textColor = 16777215;
         _loc1_.selectable = false;
         _loc1_.mouseEnabled = false;
         _loc1_.x = 4;
         _loc1_.y = -2;
         _loc1_.width = 8;
         _loc1_.height = 16;
         _loc1_.filters = BaseUtil.getGlowFilter();
         this.infoIcon.addChild(_loc1_);
         this.infoIcon.mouseChildren = false;
         this.infoIcon.buttonMode = true;
         this.infoIcon.useHandCursor = true;
         this.infoIcon.x = cellWidth - 18;
         this.infoIcon.y = 4;
         addChild(this.infoIcon);
         this.infoTooltip = MToolTipTextWithTitle.createToolTip(null,this.infoIcon,{
            "title":LangUtil.get("EXCHANGE_SHOP_WINDOW_TITLE"),
            "desc":""
         });
      }
      
      private function refreshTooltipDesc() : void
      {
         if(!this.infoTooltip || !this.data)
         {
            return;
         }
         var _loc1_:String = this.remainTimeTf.htmlText + "<br/>" + this.remainGrossTf.htmlText + "<br/>" + this.countTf.htmlText;
         this.infoTooltip.updateValue({
            "title":LangUtil.get("EXCHANGE_SHOP_WINDOW_TITLE"),
            "desc":_loc1_
         });
      }
      
      public function updateIteminfo(param1:int, param2:int) : void
      {
         this.data.exchangeCount = param1;
         this.data.singleExchanged = param2;
         this.updateNeedMaterialinfo();
         this.setRemainGross();
         this.setCount();
         this.setExchageBtnEnabled();
         this.doLayout();
         this.refreshTooltipDesc();
      }
      
      private function setItmeName() : void
      {
      }
      
      private function _onTick(param1:TimerEvent) : void
      {
         var _loc2_:String = null;
         --this.leftTime;
         var _loc3_:int = this.leftTime;
         var _loc4_:int = Math.floor(_loc3_ / 60);
         var _loc5_:int = Math.floor(_loc4_ / 60);
         var _loc6_:int = Math.floor(_loc5_ / 24);
         var _loc7_:uint = 65280;
         if(_loc6_ > 0)
         {
            _loc2_ = _loc6_ + LangUtil.get("EXCHANGE_SHOP_CELL_WINDOW_DAY");
         }
         else if(_loc5_ > 0)
         {
            _loc2_ = _loc5_ + LangUtil.get("BIGUAN_WINDOW_HOUR");
         }
         else if(_loc4_ > 0)
         {
            _loc2_ = _loc4_ + LangUtil.get("BIGUAN_WINDOW_MINUTE");
            _loc7_ = 16711680;
         }
         else if(_loc3_ > 0)
         {
            _loc7_ = 16711680;
            _loc2_ = _loc3_ + LangUtil.get("COPY_FINISH_WINDOW_SECOND");
         }
         this.remainTimeTf.htmlText = LangUtil.get("EXCHANGE_SHOP_WINDOW_REMIAN_TIME") + ":" + "<font color=\"#" + _loc7_.toString(16) + "\">" + _loc2_ + "</font>";
         this.refreshTooltipDesc();
      }
      
      private function haveexpired() : void
      {
         this.exchageBtn.enabled = false;
         this.remainTimeTf.htmlText = LangUtil.get("EXCHANGE_SHOP_WINDOW_REMIAN_TIME") + ":" + LangUtil.get("EXCHANGE_SHOP_CELL_WINDOW_HAVEEXPIRED");
         this.refreshTooltipDesc();
      }
      
      private function _onTimerComplete(param1:TimerEvent) : void
      {
         this._timer.removeEventListener(TimerEvent.TIMER_COMPLETE,this._onTimerComplete);
         this.haveexpired();
      }
      
      public function removeData() : void
      {
         this.itemIcon.removeData();
      }
      
      override public function set height(param1:Number) : void
      {
         this._height = param1;
      }
      
      private function setRemainTime() : void
      {
         this.leftTime = this.data.restTime;
         if(!this.data.isTimeLimited)
         {
            this.remainTimeTf.htmlText = LangUtil.get("EXCHANGE_SHOP_WINDOW_REMIAN_TIME") + ":" + LangUtil.get("EXCHANGE_SHOP_CELL_WINDOW_WUXIANZHI");
         }
         else if(this.leftTime == 0)
         {
            this.haveexpired();
         }
         else
         {
            this._timer = new Timer(1000,this.leftTime);
            this._timer.addEventListener(TimerEvent.TIMER,this._onTick,false,0,true);
            this._timer.addEventListener(TimerEvent.TIMER_COMPLETE,this._onTimerComplete,false,0,true);
            this._timer.start();
         }
      }
      
      public function setNeedMaterial() : void
      {
         var _loc1_:ItemWindowCell = null;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:ItemData = null;
         this.needMaterialArr = this.data.needItems;
         this.cells = [];
         this.removeItemContainer();
         var _loc2_:int = 0;
         while(_loc2_ < this.needMaterialArr.length)
         {
            _loc3_ = int(this.needMaterialArr[_loc2_].count);
            _loc4_ = int(this.needMaterialArr[_loc2_].itemid);
            _loc5_ = ItemFactory.createSingleItem(_loc4_);
            _loc5_.count = _loc3_;
            _loc1_ = new ItemWindowCell();
            _loc1_.x = _loc1_.width * (_loc2_ % rowCount) + _loc2_ % rowCount * this.hgap;
            _loc1_.y = _loc1_.height * int(_loc2_ / rowCount) + int(_loc2_ / rowCount) * this.vgap;
            _loc1_.setCellValue(_loc5_);
            _loc1_.setDataCount(_loc3_);
            _loc1_.setFilters(API.dataCenter.isBagExistItem(_loc4_) >= _loc3_);
            this.itemContainer.addChild(_loc1_);
            this.cells.push(_loc1_);
            _loc2_++;
         }
         this.updateMaterialTitleColor();
         this.doLayout();
      }
      
      private function setCount() : void
      {
         var _loc1_:int = 0;
         if(this.data.singleCountLimit == 0)
         {
            this.countTf.htmlText = LangUtil.get("EXCHANGE_SHOP_WINDOW_COUNT") + ":" + LangUtil.get("EXCHANGE_SHOP_CELL_WINDOW_WUXIANZHI");
         }
         else
         {
            _loc1_ = this.data.singleCountLimit - this.data.singleExchanged;
            _loc1_ = _loc1_ < 0 ? 0 : _loc1_;
            this.countTf.htmlText = LangUtil.get("EXCHANGE_SHOP_WINDOW_COUNT") + ":" + "<font color=\"#00ff00\">【" + _loc1_ + "】" + LangUtil.get("EXCHANGE_SHOP_CELL_WINDOW_CI") + "</font>";
         }
         if(this._boolean)
         {
            this.countTf.htmlText = LangUtil.get("EXCHANGE_SHOP_WINDOW_COUNT") + ":" + LangUtil.get("EXCHANGE_SHOP_CELL_WINDOW_WUXIANZHI_1");
         }
      }
      
      public function setCellValue(param1:Object) : void
      {
         this.removeData();
         this.data = param1;
         if(param1)
         {
            this.setIcon();
            this.setItmeName();
            this.setRemainTime();
            this.setNeedMaterial();
            this.setRemainGross();
            this.setCount();
            this.setExchageBtnEnabled();
         }
         this.doLayout();
         this.refreshTooltipDesc();
      }
      
      public function updateNeedMaterialinfo() : void
      {
         var _loc1_:int = 0;
         var _loc2_:ItemWindowCell = null;
         var _loc3_:ItemData = null;
         if(this.cells)
         {
            _loc1_ = 0;
            while(_loc1_ < this.cells.length)
            {
               _loc2_ = this.cells[_loc1_];
               _loc3_ = _loc2_.getCellValue();
               if(_loc3_.count > API.dataCenter.isBagExistItem(_loc3_.id))
               {
                  _loc2_.setFilters(false);
               }
               else
               {
                  _loc2_.setFilters(true);
               }
               _loc1_++;
            }
         }
         this.updateMaterialTitleColor();
         if(this.data)
         {
            this.setExchageBtnEnabled();
         }
      }
      
      private function setRemainGross() : void
      {
         var _loc1_:int = 0;
         this._boolean = false;
         if(this.data.totalCountLimit == 0)
         {
            this.remainGrossTf.htmlText = LangUtil.get("EXCHANGE_SHOP_WINDOW_REMAIN_GROSS") + ":" + LangUtil.get("EXCHANGE_SHOP_CELL_WINDOW_WUXIANZHI");
         }
         else if(this.data.totalCountLimit <= this.data.exchangeCount)
         {
            this.remainGrossTf.htmlText = LangUtil.get("EXCHANGE_SHOP_WINDOW_REMAIN_GROSS") + ":" + LangUtil.get("EXCHANGE_SHOP_CELL_WINDOW_DUIHUAN_WANBI");
            this._boolean = true;
         }
         else
         {
            _loc1_ = this.data.totalCountLimit - this.data.exchangeCount;
            _loc1_ = _loc1_ < 0 ? 0 : _loc1_;
            this.remainGrossTf.htmlText = LangUtil.get("EXCHANGE_SHOP_WINDOW_REMAIN_GROSS") + ":" + "<font color=\"#00ff00\">" + _loc1_ + LangUtil.get("EXCHANGE_SHOP_CELL_WINDOW_CI") + "</font>";
         }
      }
      
      public function getCellValue() : Object
      {
         return this.data;
      }
      
      private function onClickExchageBtn(param1:MouseEvent) : void
      {
         if(this.isNeedItme && (this.data.totalCountLimit > this.data.exchangeCount || this.data.totalCountLimit == 0))
         {
            API.client.requestExchange_exchange(this.data.sn);
         }
         else if(!this.isNeedItme)
         {
            API.ui.addNotice(LangUtil.get("EXCHANGE_SHOP_CELL_WINDOW_NOTICE_1"));
         }
         else
         {
            API.ui.addNotice(LangUtil.get("EXCHANGE_SHOP_CELL_WINDOW_NOTICE_2"));
         }
      }
   }
}

