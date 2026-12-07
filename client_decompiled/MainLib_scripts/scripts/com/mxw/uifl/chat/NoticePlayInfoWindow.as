package com.mxw.uifl.chat
{
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.language.CN;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.filters.GlowFilter;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   
   public class NoticePlayInfoWindow extends Sprite
   {
      
      private static var _noticePlayInfoWindow:NoticePlayInfoWindow = null;
      
      public static const WIDTH:int = 330;
      
      private var _textUp:TextField;
      
      private var _textDown:TextField;
      
      public function NoticePlayInfoWindow()
      {
         super();
         if(_noticePlayInfoWindow)
         {
            throw new Error(CN.NOTICE_PLAYER_INFO_WINDOW_SINGLETON);
         }
      }
      
      public static function getInstance() : NoticePlayInfoWindow
      {
         if(_noticePlayInfoWindow == null)
         {
            _noticePlayInfoWindow = new NoticePlayInfoWindow();
            _noticePlayInfoWindow.init();
         }
         return _noticePlayInfoWindow;
      }
      
      private function init() : void
      {
         this._textUp = this.getText();
         this._textDown = this.getText();
         this.addChild(this._textUp);
         this.addChild(this._textDown);
         this._textUp.x = this._textUp.y = 0;
         this._textDown.x = 0;
         this._textDown.y = this._textUp.y + this._textUp.height;
         this._textUp.alpha = 0;
         this._textDown.alpha = 0;
         this.mouseChildren = false;
         this.mouseEnabled = false;
         this.x = Config.STAGE_WIDTH / 2 - WIDTH / 2;
         this.y = 64;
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
         if(this._textUp.alpha > 0.1)
         {
            this._textUp.alpha -= 0.0005;
         }
         else
         {
            this._textUp.alpha = 0;
         }
         if(this._textDown.alpha > 0.1)
         {
            this._textDown.alpha -= 0.0005;
         }
         else
         {
            this._textDown.alpha = 0;
         }
         if(this._textUp.alpha == 0 && this._textDown.alpha == 0)
         {
            this.removeEventListener(Event.ENTER_FRAME,this.onEnterFrame);
            if(_noticePlayInfoWindow.parent)
            {
               _noticePlayInfoWindow.parent.removeChild(this);
               _noticePlayInfoWindow = null;
            }
         }
      }
      
      public function addNotice(param1:String, param2:String = "#ff0000") : void
      {
         var _loc3_:String = "<font color=\'" + param2 + "\'>" + param1 + "</font>";
         if(this._textDown.alpha != 0)
         {
            this._textUp.alpha = this._textDown.alpha;
            this._textUp.htmlText = this._textDown.htmlText;
         }
         this._textDown.htmlText = _loc3_;
         this._textDown.alpha = 1;
         var _loc4_:TextFormat = new TextFormat(CN.NOTICE_PLAYER_INFO_WINDOW_FONT,18);
         _loc4_.align = TextFormatAlign.CENTER;
         if(this._textUp.numLines > 1)
         {
            _loc4_.align = TextFormatAlign.LEFT;
         }
         this._textUp.setTextFormat(_loc4_);
         _loc4_.align = TextFormatAlign.CENTER;
         if(this._textDown.numLines > 1)
         {
            _loc4_.align = TextFormatAlign.LEFT;
         }
         this._textDown.setTextFormat(_loc4_);
         this.setupListener();
      }
      
      private function getText() : TextField
      {
         var _loc1_:TextField = new TextField();
         _loc1_.width = 330;
         _loc1_.height = 40;
         _loc1_.selectable = false;
         _loc1_.mouseEnabled = false;
         _loc1_.multiline = true;
         _loc1_.wordWrap = true;
         _loc1_.filters = [new GlowFilter(0,1)];
         var _loc2_:TextFormat = new TextFormat(CN.COMMON_FONT,20);
         _loc2_.align = TextFormatAlign.CENTER;
         _loc1_.defaultTextFormat = _loc2_;
         return _loc1_;
      }
   }
}

