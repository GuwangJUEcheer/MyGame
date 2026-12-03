package com.mxw.uifl.controls.tower
{
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.controls.scrollBar.SmallScrollBar;
   import com.mxw.uifl.base.utils.BaseUtil;
   import fl.events.ScrollEvent;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   
   public class TowerRecordsWindow extends MWindow
   {
      
      private static const GOLD:uint = 16773836;
      
      private static const ACCENT:uint = 16577692;
      
      private static const MUTED:uint = 14540253;
      
      private static const MODE_MINE:int = 0;
      
      private static const MODE_GLOBAL:int = 1;
      
      private static const ROW_BG_A:uint = 1513239;
      
      private static const ROW_BG_B:uint = 921102;
      
      private static const ROW_BG_ALPHA:Number = 0.35;
      
      private static const PANEL_W:Number = 456;
      
      private static const PANEL_H:Number = 400;
      
      private static const LIST_W:Number = 420;
      
      private static const VIEW_H:Number = 300;
      
      private static const ROW_H:Number = 22;
      
      private static const SCROLL_W:Number = 14;
      
      private var _panel:Sprite;
      
      private var _list:Sprite;
      
      private var _emptyTf:TextField;
      
      private var _headerBar:Shape;
      
      private var _headerFields:Array;
      
      private var _scrollBar:SmallScrollBar;
      
      private var _hit:Sprite;
      
      private var _mineBtn:MButton3;
      
      private var _globalBtn:MButton3;
      
      private var _closeBtn:MButton3;
      
      private var _scroll:Number = 0;
      
      private var _contentH:Number = 0;
      
      private var _mode:int = MODE_MINE;
      
      private var _mineRecords:Array;
      
      private var _globalRecords:Array;
      
      public function TowerRecordsWindow()
      {
         super();
         this._mineRecords = [];
         this._globalRecords = [];
         this._headerFields = [];
         this.createUI();
         title = "通关记录";
         addEventListener(Event.REMOVED_FROM_STAGE,this.onRemoved,false,0,true);
      }
      
      private function onRemoved(param1:Event) : void
      {
         this.clearList();
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         this.clearList();
         super.onCloseBtnClick(param1);
      }
      
      private function createUI() : void
      {
         background = new MWindow_background();
         background.width = 480;
         background.height = 480;
         addChild(background);
         titleTextField = new TextField();
         addChild(titleTextField);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         this._panel = this.createTexturedPanel(PANEL_W,PANEL_H);
         this._panel.x = 12;
         this._panel.y = 42;
         addChild(this._panel);
         this._mineBtn = BaseUtil.getButton("我的记录",this.onModeClick);
         this._mineBtn.name = "0";
         this._mineBtn.isScale9Grid = false;
         this._mineBtn.width = 110;
         this._mineBtn.x = 80;
         this._mineBtn.y = 12;
         this._mineBtn.selected = true;
         this._panel.addChild(this._mineBtn);
         this._globalBtn = BaseUtil.getButton("全服最快",this.onModeClick);
         this._globalBtn.name = "1";
         this._globalBtn.isScale9Grid = false;
         this._globalBtn.width = 110;
         this._globalBtn.x = 260;
         this._globalBtn.y = 12;
         this._globalBtn.selected = false;
         this._panel.addChild(this._globalBtn);
         this._headerBar = new Shape();
         this._headerBar.graphics.lineStyle(1,3355443);
         this._headerBar.graphics.beginFill(2171169);
         this._headerBar.graphics.drawRect(0,0,LIST_W,26);
         this._headerBar.graphics.endFill();
         this._headerBar.x = 16;
         this._headerBar.y = 48;
         this._panel.addChild(this._headerBar);
         var i:int = 0;
         while(i < 4)
         {
            var hf:TextField = this.createRankTextField(0,50,80,22,TextFormatAlign.CENTER);
            hf.filters = BaseUtil.getGlowFilter(6824704);
            this._panel.addChild(hf);
            this._headerFields.push(hf);
            i++;
         }
         this.refreshHeader();
         this._hit = new Sprite();
         this._hit.x = 16;
         this._hit.y = 80;
         this._hit.graphics.beginFill(0,0);
         this._hit.graphics.drawRect(0,0,LIST_W + 20,VIEW_H);
         this._hit.graphics.endFill();
         this._hit.mouseEnabled = true;
         this._hit.addEventListener(MouseEvent.MOUSE_WHEEL,this.onWheel,false,0,true);
         this._panel.addChild(this._hit);
         this._list = new Sprite();
         this._list.x = 16;
         this._list.y = 80;
         this._list.scrollRect = new Rectangle(0,0,LIST_W,VIEW_H);
         this._panel.addChild(this._list);
         this._emptyTf = this.createRankTextField(16,200,LIST_W,30,TextFormatAlign.CENTER);
         this._emptyTf.text = "暂无通关记录";
         this._emptyTf.textColor = MUTED;
         this._emptyTf.filters = BaseUtil.getGlowFilter(6824704);
         this._emptyTf.visible = false;
         this._panel.addChild(this._emptyTf);
         this._scrollBar = new SmallScrollBar();
         this._scrollBar.width = SCROLL_W;
         this._scrollBar.height = VIEW_H;
         this._scrollBar.x = 16 + LIST_W + 4;
         this._scrollBar.y = 80;
         this._scrollBar.lineScrollSize = ROW_H;
         this._scrollBar.visible = false;
         this._scrollBar.addEventListener(ScrollEvent.SCROLL,this.onScroll,false,0,true);
         this._panel.addChild(this._scrollBar);
         this._panel.addEventListener(MouseEvent.MOUSE_WHEEL,this.onWheel,false,0,true);
         this._closeBtn = BaseUtil.getButton("关闭",this.onCloseBtnClick);
         this._closeBtn.isScale9Grid = false;
         this._closeBtn.width = 90;
         this._closeBtn.x = int((480 - 90) / 2);
         this._closeBtn.y = 448;
         addChild(this._closeBtn);
      }
      
      public function setData(param1:Object) : void
      {
         this._mineRecords = [];
         this._globalRecords = [];
         if(param1)
         {
            if(param1.mine is Array)
            {
               this._mineRecords = param1.mine as Array;
            }
            else if(param1.records is Array)
            {
               this._mineRecords = param1.records as Array;
            }
            if(param1.global is Array)
            {
               this._globalRecords = param1.global as Array;
            }
         }
         this._mode = MODE_MINE;
         this._mineBtn.selected = true;
         this._globalBtn.selected = false;
         this.renderCurrent();
      }
      
      private function onModeClick(param1:MouseEvent) : void
      {
         var next:int = int(param1.currentTarget.name);
         if(next != MODE_MINE && next != MODE_GLOBAL)
         {
            return;
         }
         if(this._mode == next)
         {
            return;
         }
         this._mode = next;
         this._mineBtn.selected = this._mode == MODE_MINE;
         this._globalBtn.selected = this._mode == MODE_GLOBAL;
         this.renderCurrent();
      }
      
      private function getColWidths() : Array
      {
         if(this._mode == MODE_GLOBAL)
         {
            return [70,160,90,100];
         }
         return [80,220,120];
      }
      
      private function getColHeaders() : Array
      {
         if(this._mode == MODE_GLOBAL)
         {
            return ["层数","关卡名称","最快用时","保持者"];
         }
         return ["层数","关卡名称","最快用时"];
      }
      
      private function refreshHeader() : void
      {
         var widths:Array = this.getColWidths();
         var headers:Array = this.getColHeaders();
         var x:Number = 16;
         var i:int = 0;
         while(i < this._headerFields.length)
         {
            var hf:TextField = this._headerFields[i] as TextField;
            if(i < headers.length)
            {
               hf.visible = true;
               hf.x = x;
               hf.width = widths[i];
               hf.text = headers[i];
               x += widths[i];
            }
            else
            {
               hf.visible = false;
               hf.text = "";
            }
            i++;
         }
      }
      
      private function renderCurrent() : void
      {
         this.refreshHeader();
         this.clearList();
         var records:Array = this._mode == MODE_GLOBAL ? this._globalRecords : this._mineRecords;
         if(!records || records.length == 0)
         {
            this._emptyTf.visible = true;
            this._emptyTf.text = this._mode == MODE_GLOBAL ? "暂无全服记录" : "暂无通关记录";
            this._scrollBar.visible = false;
            this._contentH = 0;
            this._scroll = 0;
            this.applyScroll();
            return;
         }
         this._emptyTf.visible = false;
         var widths:Array = this.getColWidths();
         var i:int = 0;
         var y:Number = 0;
         while(i < records.length)
         {
            var rec:Object = records[i];
            var row:Sprite = new Sprite();
            row.y = y;
            var bg:Shape = new Shape();
            bg.graphics.beginFill(i % 2 == 0 ? ROW_BG_A : ROW_BG_B,ROW_BG_ALPHA);
            bg.graphics.drawRect(0,0,LIST_W,ROW_H - 2);
            bg.graphics.endFill();
            row.addChild(bg);
            var level:int = int(rec.level);
            var name:String = rec.name ? String(rec.name) : "第" + level + "层";
            var bestMs:int = int(rec.bestMs);
            var values:Array = null;
            if(this._mode == MODE_GLOBAL)
            {
               var holder:String = rec.holderName ? String(rec.holderName) : "-";
               values = ["第" + level + "层",name,this.formatHms(int(bestMs / 1000)),holder];
            }
            else
            {
               values = ["第" + level + "层",name,this.formatHms(int(bestMs / 1000))];
            }
            var cx:Number = 0;
            var j:int = 0;
            while(j < values.length)
            {
               var cell:TextField = this.createRankTextField(cx,2,widths[j],ROW_H - 4,TextFormatAlign.CENTER);
               cell.text = values[j];
               cell.filters = BaseUtil.getGlowFilter(6824704);
               row.addChild(cell);
               cx += widths[j];
               j++;
            }
            this._list.addChild(row);
            y += ROW_H;
            i++;
         }
         this._contentH = y;
         this._scroll = 0;
         this.applyScroll();
         this.updateScrollBar();
      }
      
      private function clearList() : void
      {
         if(this._list)
         {
            while(this._list.numChildren > 0)
            {
               this._list.removeChildAt(0);
            }
         }
      }
      
      private function applyScroll() : void
      {
         if(this._list)
         {
            this._list.scrollRect = new Rectangle(0,this._scroll,LIST_W,VIEW_H);
         }
      }
      
      private function updateScrollBar() : void
      {
         var maxScroll:Number = Math.max(0,this._contentH - VIEW_H);
         if(maxScroll <= 0)
         {
            this._scrollBar.visible = false;
            this._scroll = 0;
            this.applyScroll();
            return;
         }
         this._scrollBar.visible = true;
         this._scrollBar.setScrollProperties(VIEW_H,0,maxScroll,ROW_H);
         this._scrollBar.scrollPosition = this._scroll;
         this._scrollBar.validateNow();
      }
      
      private function onScroll(param1:ScrollEvent) : void
      {
         this._scroll = this._scrollBar.scrollPosition;
         this.applyScroll();
      }
      
      private function onWheel(param1:MouseEvent) : void
      {
         var maxScroll:Number = Math.max(0,this._contentH - VIEW_H);
         if(maxScroll <= 0)
         {
            return;
         }
         this._scroll -= param1.delta * ROW_H;
         if(this._scroll < 0)
         {
            this._scroll = 0;
         }
         if(this._scroll > maxScroll)
         {
            this._scroll = maxScroll;
         }
         this.applyScroll();
         if(this._scrollBar.visible)
         {
            this._scrollBar.scrollPosition = this._scroll;
         }
      }
      
      private function createTexturedPanel(param1:Number, param2:Number, param3:uint = 1315860) : Sprite
      {
         var panel:Sprite = new Sprite();
         panel.graphics.lineStyle(2,2236962);
         panel.graphics.beginFill(param3,0.9);
         panel.graphics.drawRect(0,0,param1,param2);
         panel.graphics.endFill();
         panel.graphics.lineStyle(1,3355443,0.5);
         panel.graphics.moveTo(8,8);
         panel.graphics.lineTo(param1 - 8,8);
         panel.graphics.moveTo(8,param2 - 8);
         panel.graphics.lineTo(param1 - 8,param2 - 8);
         return panel;
      }
      
      private function createRankTextField(param1:Number, param2:Number, param3:Number, param4:Number, param5:String) : TextField
      {
         var tf:TextField = new TextField();
         tf.x = param1;
         tf.y = param2;
         tf.width = param3;
         tf.height = param4;
         tf.mouseEnabled = false;
         tf.selectable = false;
         tf.autoSize = TextFieldAutoSize.NONE;
         var fmt:TextFormat = new TextFormat("宋体",12,ACCENT,false,null,null,null,null,param5);
         tf.defaultTextFormat = fmt;
         tf.setTextFormat(fmt);
         return tf;
      }
      
      private function formatHms(totalSec:int) : String
      {
         if(totalSec < 0)
         {
            totalSec = 0;
         }
         var h:int = int(totalSec / 3600);
         var m:int = int(totalSec % 3600 / 60);
         var s:int = totalSec % 60;
         return this.pad2(h) + ":" + this.pad2(m) + ":" + this.pad2(s);
      }
      
      private function pad2(n:int) : String
      {
         return n < 10 ? "0" + n : String(n);
      }
   }
}

