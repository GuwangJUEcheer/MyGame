package com.mxw.uifl.controls.bounty
{
   import com.mxw.common.API;
   import com.mxw.common.tools.StringTool;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MWindow;
   import flash.display.DisplayObject;
   import flash.display.GradientType;
   import flash.display.SpreadMethod;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.filters.GlowFilter;
   import flash.geom.Matrix;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.utils.Timer;
   
   public class BountyTrackerWindow extends MWindow
   {
      
      private static const ROW_HEIGHT:Number = 64;
      
      private static const REFRESH_INTERVAL:int = 5000;
      
      private var _background:DisplayObject;
      
      private var _expandBtn:MButton3;
      
      private var _content:Sprite;
      
      private var _entries:Array = [];
      
      private var _trackerWidth:Number = 184;
      
      private var _contentHeight:Number = 0;
      
      private var _refreshTimer:Timer;
      
      public function BountyTrackerWindow()
      {
         super();
         isDestroy = false;
         isDrag = false;
         this.createUI();
         this.visible = false;
         this._refreshTimer = new Timer(REFRESH_INTERVAL);
         this._refreshTimer.addEventListener(TimerEvent.TIMER,this.onRefreshTimer,false,0,true);
         addEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage,false,0,true);
         addEventListener(Event.REMOVED_FROM_STAGE,this.onRemovedFromStage,false,0,true);
      }
      
      private function createUI() : void
      {
         this._background = new TrackerTitleSKin();
         addChild(this._background);
         this._trackerWidth = this._background.width;
         var title:TextField = this.createText("悬赏追踪",12,16755370,false,0,3,this._trackerWidth);
         var titleFormat:TextFormat = title.defaultTextFormat;
         titleFormat.align = "center";
         title.defaultTextFormat = titleFormat;
         title.setTextFormat(titleFormat);
         addChild(title);
         this._expandBtn = new BranchButton();
         this._expandBtn.x = this._trackerWidth - this._expandBtn.width - 4;
         this._expandBtn.y = 2;
         this._expandBtn.selected = true;
         this._expandBtn.addEventListener(MouseEvent.CLICK,this.onToggle,false,0,true);
         addChild(this._expandBtn);
         this._content = new Sprite();
         this._content.y = this._background.height;
         addChild(this._content);
         this.drawBackground();
      }
      
      public function setTrackingData(param1:Array) : void
      {
         this._entries = param1 ? param1.concat() : [];
         this.renderEntries();
         this.visible = this._entries.length > 0;
         if(this._entries.length > 0 && stage)
         {
            if(!this._refreshTimer.running)
            {
               this._refreshTimer.start();
            }
         }
         else
         {
            this._refreshTimer.stop();
            this._refreshTimer.reset();
         }
      }
      
      public function refreshNow() : void
      {
         this.requestTracking();
      }
      
      override public function get width() : Number
      {
         return this._trackerWidth;
      }
      
      override public function get height() : Number
      {
         if(!this._expandBtn || !this._expandBtn.selected)
         {
            return this._background ? this._background.height : 26;
         }
         return (this._background ? this._background.height : 26) + this._contentHeight;
      }
      
      private function renderEntries() : void
      {
         var i:int = 0;
         var data:Object = null;
         var row:Sprite = null;
         var location:String = null;
         var color:uint = 0;
         while(this._content.numChildren > 0)
         {
            this._content.removeChildAt(0);
         }
         this._content.graphics.clear();
         i = 0;
         while(i < this._entries.length)
         {
            data = this._entries[i];
            row = new Sprite();
            row.y = i * ROW_HEIGHT;
            row.graphics.beginFill(2437447,i % 2 == 0 ? 0.5 : 0.34);
            row.graphics.drawRect(0,0,this._trackerWidth,ROW_HEIGHT);
            row.graphics.endFill();
            row.graphics.lineStyle(1,7303023,0.35);
            row.graphics.moveTo(5,ROW_HEIGHT - 1);
            row.graphics.lineTo(this._trackerWidth - 5,ROW_HEIGHT - 1);
            row.addChild(this.createText(String(i + 1) + "、目标：" + this.safeText(data.targetName),12,16763904,true,8,3,this._trackerWidth - 16));
            location = this.formatLocation(data);
            color = uint(!Boolean(data.online) ? 10066329 : (Boolean(data.inSafeArea) ? 6732650 : 10079487));
            row.addChild(this.createText(location,12,color,false,8,23,this._trackerWidth - 16));
            row.addChild(this.createText("击杀次数：" + Math.max(0,int(data.killCount)) + "/" + Math.max(1,int(data.requiredKills)),12,16777215,false,8,43,this._trackerWidth - 16));
            this._content.addChild(row);
            i++;
         }
         this._contentHeight = this._entries.length * ROW_HEIGHT;
         this._content.visible = this._expandBtn.selected;
         this.drawBackground();
         dispatchEvent(new Event(Event.RESIZE));
      }
      
      private function formatLocation(param1:Object) : String
      {
         if(!param1 || !Boolean(param1.online))
         {
            return "位置：离线，暂时无法定位";
         }
         var channel:String = int(param1.channelId) > 0 ? int(param1.channelId) + "线" : "未知线路";
         if(Boolean(param1.inSafeArea))
         {
            return "位置：" + channel + " · 安全区域内";
         }
         var mapName:String = int(param1.mapId) > 0 ? StringTool.getMapString(int(param1.mapId)) : "定位中";
         return "位置：" + channel + " · " + mapName;
      }
      
      private function safeText(param1:*) : String
      {
         return param1 == null || String(param1).length == 0 ? "未知目标" : String(param1);
      }
      
      private function createText(param1:String, param2:int, param3:uint, param4:Boolean, param5:Number, param6:Number, param7:Number) : TextField
      {
         var field:TextField = new TextField();
         field.defaultTextFormat = new TextFormat("_sans",param2,param3,param4);
         field.text = param1 ? param1 : "";
         field.x = param5;
         field.y = param6;
         field.width = param7;
         field.height = 21;
         field.mouseEnabled = false;
         field.selectable = false;
         field.filters = [new GlowFilter(0,0.85,2,2,4)];
         return field;
      }
      
      private function drawBackground() : void
      {
         var matrix:Matrix = new Matrix();
         matrix.createGradientBox(this.width,Math.max(this.height,1),Math.PI / 2,0,0);
         this.graphics.clear();
         this.graphics.beginGradientFill(GradientType.LINEAR,[4801347,4801347],[0.86,0],[0,255],matrix,SpreadMethod.REFLECT);
         this.graphics.drawRoundRect(0,0,this.width,this.height,10);
         this.graphics.endFill();
      }
      
      private function onToggle(param1:MouseEvent) : void
      {
         this._expandBtn.selected = !this._expandBtn.selected;
         this._content.visible = this._expandBtn.selected;
         this.drawBackground();
         dispatchEvent(new Event(Event.RESIZE));
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.requestTracking();
         if(!this._refreshTimer.running)
         {
            this._refreshTimer.start();
         }
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this._refreshTimer.stop();
         this._refreshTimer.reset();
      }
      
      private function onRefreshTimer(param1:TimerEvent) : void
      {
         this.requestTracking();
      }
      
      private function requestTracking() : void
      {
         try
         {
            if(API.client)
            {
               API.client.requestBountyTracking();
            }
         }
         catch(e:Error)
         {
         }
      }
   }
}

