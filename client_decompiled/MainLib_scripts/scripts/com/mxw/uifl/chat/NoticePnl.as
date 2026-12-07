package com.mxw.uifl.chat
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.language.CN;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.TimerEvent;
   import flash.filters.GlowFilter;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   import flash.utils.Timer;
   
   public class NoticePnl extends Sprite
   {
      
      private const MAX_LINES:int = 8;
      
      private var textFields:Array;
      
      private var _showTimer:Timer;
      
      private const TIME_SHOW:int = 10;
      
      public function NoticePnl()
      {
         super();
         this.mouseChildren = false;
         this.mouseEnabled = false;
         this._showTimer = new Timer(500,0);
         this._showTimer.addEventListener(TimerEvent.TIMER,this.onTimeHand);
         this.textFields = new Array();
         this.x = Config.STAGE_WIDTH - 250;
         this.y = Config.STAGE_HEIGHT - 125;
      }
      
      private function setFormat(param1:TextField) : void
      {
         var _loc2_:TextFormat = new TextFormat();
         _loc2_.font = CN.COMMON_FONT;
         _loc2_.size = 12;
         _loc2_.align = TextFormatAlign.RIGHT;
         param1.defaultTextFormat = _loc2_;
         param1.setTextFormat(_loc2_);
         param1.width = 250;
         param1.autoSize = TextFieldAutoSize.RIGHT;
         param1.filters = [new GlowFilter(0,1,2,2,4,3)];
      }
      
      private function setupListener() : void
      {
         if(!this.hasEventListener(Event.ENTER_FRAME))
         {
            this.addEventListener(Event.ENTER_FRAME,this.onEnterFrame);
         }
      }
      
      private function onEnterFrame(param1:Event) : void
      {
         if(this.textFields.length == 0)
         {
            this.removeEventListener(Event.ENTER_FRAME,this.onEnterFrame);
         }
      }
      
      private function doLayout() : void
      {
         var _loc3_:TextField = null;
         var _loc1_:int = 0;
         var _loc2_:* = int(this.textFields.length - 1);
         while(_loc2_ >= 0)
         {
            _loc3_ = this.textFields[_loc2_];
            _loc3_.y = _loc1_ - _loc3_.textHeight;
            _loc1_ = _loc3_.y - 5;
            _loc2_--;
         }
      }
      
      public function addNotice(param1:String) : void
      {
         API.dataCenter.selectInfoWindowCharInfoData.push(param1);
         if(API.ui.content.selectInfoWindow)
         {
            API.ui.content.selectInfoWindow.setCharInfoData(param1);
         }
         this._showTimer.delay = 1000;
         this._showTimer.reset();
         this._showTimer.start();
         this.alpha = 1;
         var _loc2_:TextField = new TextField();
         _loc2_.multiline = _loc2_.wordWrap = true;
         _loc2_.mouseEnabled = false;
         _loc2_.selectable = false;
         this.setFormat(_loc2_);
         _loc2_.htmlText = param1;
         addChild(_loc2_);
         this.textFields.push(_loc2_);
         this.doLayout();
         this.setupListener();
         if(this.textFields.length > this.MAX_LINES)
         {
            this.removeChild(this.textFields.shift());
         }
      }
      
      private function onTimeHand(param1:TimerEvent) : void
      {
         var _loc3_:int = 0;
         var _loc4_:* = 0;
         var _loc2_:int = Timer(param1.currentTarget).currentCount;
         if(_loc2_ >= this.TIME_SHOW)
         {
            Timer(param1.currentTarget).delay = 50;
            this.alpha = (10 - (_loc2_ - this.TIME_SHOW)) / 10;
         }
         else
         {
            this.alpha = 1;
         }
         if(this.alpha <= 0.1)
         {
            this.alpha = 0;
            _loc3_ = int(this.textFields.length);
            _loc4_ = int(_loc3_ - 1);
            while(_loc4_ >= 0)
            {
               if(TextField(this.textFields[_loc4_]).parent)
               {
                  this.removeChild(this.textFields.shift());
               }
               _loc4_--;
            }
            this.textFields = new Array();
            this._showTimer.reset();
         }
      }
   }
}

