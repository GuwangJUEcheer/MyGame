package com.mxw.uifl.chat
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.Util;
   import com.mxw.uifl.controls.yiZhi.YiZhiManager;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.TextEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   import flash.utils.Dictionary;
   import flash.utils.getTimer;
   
   public class NoticeMidWindow extends Sprite
   {
      
      public static const WIDTH:int = 2000;
      
      private static const COPY_RED_MAX_VISIBLE:int = 5;
      
      private static const COPY_RED_MAX_PENDING:int = 20;
      
      private static const COPY_RED_FAST_FADE_STEP:Number = 0.12;
      
      private static const NOTICE_GAP:Number = 2;
      
      private static const ACHIEVEMENT_HOLD_MS:int = 15000;
      
      private static const ACHIEVEMENT_FADE_MS:int = 5000;
      
      private static var _single:Boolean = false;
      
      private static var _noticeMidWindowCJ:NoticeMidWindow = null;
      
      private static var _noticeMIdWindowCopyYellow:NoticeMidWindow = null;
      
      private static var _noticeMIdWindowCopyRed:NoticeMidWindow = null;
      
      private var container:Sprite;
      
      private var _color:uint = 16776960;
      
      private var textFields:Array;
      
      private var pendingNotices:Array;
      
      private var noticeBirths:Dictionary;
      
      private var copyRedFastExit:Boolean = false;
      
      private var _positionType:int;
      
      private var _fontSize:int = 20;
      
      public function NoticeMidWindow(param1:int = 20, param2:int = 16776960, param3:int = 1)
      {
         super();
         if(!_single)
         {
            throw new Error(CN.NOTICE_WINDOW_SAY);
         }
         this._fontSize = param1;
         this._color = param2;
         this._positionType = param3;
      }
      
      public static function getInstanceCopyYellow() : NoticeMidWindow
      {
         if(_noticeMIdWindowCopyYellow == null)
         {
            _single = true;
            _noticeMIdWindowCopyYellow = new NoticeMidWindow(20,16776960,3);
            _noticeMIdWindowCopyYellow.init();
            _single = false;
         }
         return _noticeMIdWindowCopyYellow;
      }
      
      public static function getInstance() : NoticeMidWindow
      {
         if(_noticeMidWindowCJ == null)
         {
            _single = true;
            _noticeMidWindowCJ = new NoticeMidWindow();
            _noticeMidWindowCJ.init();
            _single = false;
         }
         return _noticeMidWindowCJ;
      }
      
      public static function getInstanceCopyRed() : NoticeMidWindow
      {
         if(_noticeMIdWindowCopyRed == null)
         {
            _single = true;
            _noticeMIdWindowCopyRed = new NoticeMidWindow(20,16776960,4);
            _noticeMIdWindowCopyRed.init();
            _single = false;
         }
         return _noticeMIdWindowCopyRed;
      }
      
      private function setFormat(param1:TextField) : void
      {
         var _loc2_:TextFormat = new TextFormat(CN.COMMON_FONT,this._fontSize,this._color,true,null,null,null,null,TextFormatAlign.CENTER,null,null,null,5);
         param1.defaultTextFormat = _loc2_;
         param1.selectable = false;
         param1.filters = Util.getFilter();
      }
      
      private function init() : void
      {
         this.mouseChildren = true;
         this.mouseEnabled = false;
         this.container = new Sprite();
         addChild(this.container);
         this.container.mouseChildren = true;
         this.container.mouseEnabled = false;
         this.textFields = new Array();
         this.pendingNotices = new Array();
         this.noticeBirths = new Dictionary(true);
         this.position();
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
         var _loc2_:TextField = null;
         if(this._positionType == 4)
         {
            if(this.copyRedFastExit && this.textFields.length > 0)
            {
               _loc2_ = this.textFields[0] as TextField;
               _loc2_.alpha -= COPY_RED_FAST_FADE_STEP;
               if(_loc2_.alpha <= 0.1)
               {
                  this.removeNoticeAt(0);
                  this.copyRedFastExit = false;
                  this.showPendingNotices();
               }
            }
            else
            {
               this.fadeNormalNotices();
               this.showPendingNotices();
            }
         }
         else
         {
            this.fadeNormalNotices();
         }
         if(this.textFields.length == 0 && this.pendingNotices.length == 0)
         {
            this.removeEventListener(Event.ENTER_FRAME,this.onEnterFrame);
         }
      }
      
      private function fadeNormalNotices() : void
      {
         var _loc1_:int = this.textFields.length - 1;
         var _loc2_:TextField = null;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         while(_loc1_ >= 0)
         {
            _loc2_ = this.textFields[_loc1_] as TextField;
            if(this._positionType == 1)
            {
               _loc3_ = int(this.noticeBirths[_loc2_]);
               _loc4_ = getTimer() - _loc3_;
               if(_loc4_ <= ACHIEVEMENT_HOLD_MS)
               {
                  _loc2_.alpha = 1;
               }
               else
               {
                  _loc2_.alpha = 1 - (_loc4_ - ACHIEVEMENT_HOLD_MS) / ACHIEVEMENT_FADE_MS;
               }
               if(_loc2_.alpha <= 0.1)
               {
                  this.removeNoticeAt(_loc1_);
               }
            }
            else if(_loc2_.alpha > 0.1)
            {
               _loc2_.alpha -= 0.0025;
            }
            else
            {
               this.removeNoticeAt(_loc1_);
            }
            _loc1_--;
         }
      }
      
      private function removeNoticeAt(param1:int) : void
      {
         var _loc2_:TextField = null;
         if(param1 < 0 || param1 >= this.textFields.length)
         {
            return;
         }
         _loc2_ = this.textFields[param1] as TextField;
         if(_loc2_ != null)
         {
            _loc2_.removeEventListener(TextEvent.LINK,this.onNoticeLink);
            delete this.noticeBirths[_loc2_];
         }
         if(_loc2_ != null && this.container.contains(_loc2_))
         {
            this.container.removeChild(_loc2_);
         }
         this.textFields.splice(param1,1);
         this.doLayout();
      }
      
      private function doLayout() : void
      {
         var _loc4_:TextField = null;
         var _loc1_:Number = 0;
         var _loc2_:Number = 0;
         var _loc3_:int = 0;
         while(_loc3_ < this.textFields.length)
         {
            _loc1_ += (this.textFields[_loc3_] as TextField).height;
            if(_loc3_ > 0)
            {
               _loc1_ += NOTICE_GAP;
            }
            _loc3_++;
         }
         _loc2_ = -_loc1_;
         _loc3_ = 0;
         while(_loc3_ < this.textFields.length)
         {
            _loc4_ = this.textFields[_loc3_] as TextField;
            _loc4_.y = _loc2_;
            _loc2_ += _loc4_.height + NOTICE_GAP;
            _loc3_++;
         }
      }
      
      public function position() : void
      {
         if(this._positionType == 4)
         {
            this.container.x = (Config.STAGE_WIDTH - this.container.width) / 2;
            this.container.y = Math.max(Config.STAGE_HEIGHT / 6,130);
         }
         else if(this._positionType == 1)
         {
            this.container.x = (Config.STAGE_WIDTH - this.container.width) / 2;
            this.container.y = Math.max(Config.STAGE_HEIGHT / 4,Config.STAGE_MIN_HEIGHT / 4);
         }
         else
         {
            this.container.x = (Config.STAGE_WIDTH - this.container.width) / 2;
            this.container.y = Math.max(Config.STAGE_HEIGHT / 2,Config.STAGE_MIN_HEIGHT / 2);
         }
      }
      
      public function addNotice(param1:String, param2:String = "#FFFF00") : void
      {
         param1 = this.replaceYizhi(param1);
         if(this._positionType == 4 && this.textFields.length >= COPY_RED_MAX_VISIBLE)
         {
            this.pendingNotices.push({
               "text":param1,
               "color":param2
            });
            while(this.pendingNotices.length > COPY_RED_MAX_PENDING)
            {
               this.pendingNotices.shift();
            }
            this.copyRedFastExit = true;
            this.setupListener();
            return;
         }
         this.createNotice(param1,param2);
         this.setupListener();
      }
      
      private function createNotice(param1:String, param2:String) : void
      {
         var _loc3_:TextField = new TextField();
         var _loc4_:Boolean = param1 != null && param1.indexOf("<a ") != -1;
         this.setFormat(_loc3_);
         _loc3_.width = 800;
         if(this.hasInlineHtml(param1))
         {
            _loc3_.htmlText = param1;
         }
         else
         {
            _loc3_.htmlText = "<font color=\'" + param2 + "\'>" + param1 + "</font>";
         }
         _loc3_.mouseEnabled = _loc4_;
         _loc3_.selectable = false;
         _loc3_.multiline = true;
         _loc3_.wordWrap = true;
         _loc3_.autoSize = TextFieldAutoSize.LEFT;
         if(_loc4_)
         {
            _loc3_.addEventListener(TextEvent.LINK,this.onNoticeLink,false,0,true);
         }
         this.container.addChild(_loc3_);
         this.container.x = (Config.STAGE_WIDTH - _loc3_.width) / 2;
         this.textFields.push(_loc3_);
         this.noticeBirths[_loc3_] = getTimer();
         this.doLayout();
      }
      
      private function onNoticeLink(param1:TextEvent) : void
      {
         var _loc2_:String = param1.text == null ? "" : param1.text;
         var _loc3_:int = 0;
         if(_loc2_.indexOf("npc") == 0)
         {
            _loc3_ = int(parseInt(_loc2_.substr(3)));
            if(_loc3_ > 0)
            {
               API.ui.qusetClickText(3,_loc3_);
            }
         }
      }
      
      private function showPendingNotices() : void
      {
         var _loc1_:Object = null;
         if(this._positionType != 4)
         {
            return;
         }
         while(this.textFields.length < COPY_RED_MAX_VISIBLE && this.pendingNotices.length > 0)
         {
            _loc1_ = this.pendingNotices.shift();
            this.createNotice(String(_loc1_.text),String(_loc1_.color));
         }
         if(this.textFields.length >= COPY_RED_MAX_VISIBLE && this.pendingNotices.length > 0)
         {
            this.copyRedFastExit = true;
         }
      }
      
      private function hasInlineHtml(param1:String) : Boolean
      {
         if(param1 == null)
         {
            return false;
         }
         return param1.indexOf("<font") != -1 || param1.indexOf("<a ") != -1;
      }
      
      private function replaceYizhi(param1:String) : String
      {
         var _loc2_:String = param1;
         var _loc3_:RegExp = /<yizhi>.*?<\/yizhi>/gim;
         var _loc4_:Array = null;
         var _loc5_:int = 0;
         if(_loc2_ == null || _loc2_ == "")
         {
            return _loc2_;
         }
         _loc4_ = _loc2_.match(_loc3_);
         if(_loc4_ == null)
         {
            return _loc2_;
         }
         while(_loc5_ < _loc4_.length)
         {
            _loc2_ = _loc2_.replace(_loc4_[_loc5_],this.getYizhiName(_loc4_[_loc5_]));
            _loc5_++;
         }
         return _loc2_;
      }
      
      private function getYizhiName(param1:String) : String
      {
         var _loc2_:String = "<yizhi>";
         var _loc3_:String = "</yizhi>";
         var _loc4_:int = param1.search(_loc2_);
         var _loc5_:int = param1.search(_loc3_);
         var _loc6_:int = 0;
         if(_loc4_ == -1 || _loc5_ == -1)
         {
            return param1;
         }
         _loc6_ = int(param1.substring(_loc4_ + _loc2_.length,_loc5_));
         return YiZhiManager.getInstance().getYiZhiNameById(_loc6_);
      }
   }
}

