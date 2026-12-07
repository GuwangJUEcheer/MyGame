package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.utils.Util;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MWindow;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.StyleSheet;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   
   public class PopupTipPane extends MWindow
   {
      
      private var isComplete:Boolean = false;
      
      private var bg:DisplayObject;
      
      private var contentText:TextField;
      
      private var _width:int = 343;
      
      private var _data:Object;
      
      private var _height:int = 321;
      
      public function PopupTipPane()
      {
         super();
         this.createUI();
         isDrag = false;
      }
      
      public function setData(param1:Object) : void
      {
         this.removieData();
         this._data = param1;
         if(this.isComplete)
         {
            this.startSetData();
         }
      }
      
      private function createUI() : void
      {
         var _loc1_:int = 290;
         var _loc2_:TextFormat = new TextFormat();
         _loc2_.size = 18;
         _loc2_.bold = true;
         _loc2_.color = 16737792;
         var _loc3_:StyleSheet = new StyleSheet();
         _loc3_.parseCSS("a:hover {text-decoration: underline;}");
         this.contentText = new TextField();
         this.contentText.multiline = true;
         this.contentText.wordWrap = true;
         this.contentText.styleSheet = _loc3_;
         this.contentText.width = _loc1_;
         this.contentText.selectable = false;
         this.contentText.height = 90;
         this.contentText.autoSize = TextFieldAutoSize.CENTER;
         this.contentText.mouseWheelEnabled = false;
         this.contentText.x = 32;
         this.contentText.y = 54;
         closeBtn = new PopupTipBtn();
         title = "";
         background = new Sprite();
         addChild(background);
         var _loc4_:UISwfMovieClipAgent = new UISwfMovieClipAgent("UISwf_PopUpTip_Background",true);
         this.bg = _loc4_.mcIgnoreLoading;
         if(_loc4_.content)
         {
            Sprite(background).addChild(this.bg);
            this.completebg();
         }
         else
         {
            this.bg.addEventListener(Event.COMPLETE,this.bgComplete,false,0,true);
         }
         addChild(this.contentText);
         titleTextField = new TextField();
         addChild(titleTextField);
         var _loc5_:StyleSheet = new StyleSheet();
         _loc5_.parseCSS("a {color:#00ff00;} a:hover {color:#00ff00; text-decoration: underline;}");
      }
      
      private function startSetData() : void
      {
         var _loc1_:String = null;
         var _loc2_:StyleSheet = null;
         if(this._data)
         {
            closeBtn.x = this._width - closeBtn.width - 25;
            closeBtn.y = 0;
            _loc1_ = (this._data.content as String).replace("<a href=\"#\">","<a href=\"event:popuplink\">");
            _loc1_ = _loc1_.replace("<a href=\'#\'>","<a href=\'event:popuplink\'>");
            this.contentText.htmlText = _loc1_;
            if(this._data.hasOwnProperty("url") && this._data.url != null && this._data.url != undefined && this._data.url.length > 0)
            {
               _loc2_ = new StyleSheet();
               _loc2_.parseCSS("a:hover {text-decoration: underline;");
               this.contentText.styleSheet = _loc2_;
               this.contentText.addEventListener(MouseEvent.CLICK,this.goToUrl,false,0,true);
            }
            else
            {
               _loc2_ = new StyleSheet();
               _loc2_.parseCSS("");
               this.contentText.styleSheet = _loc2_;
            }
         }
      }
      
      override public function get height() : Number
      {
         return this._height;
      }
      
      private function completebg() : void
      {
         this.isComplete = true;
         addChild(closeBtn);
         this.startSetData();
      }
      
      public function setTextFiledValue(param1:String) : void
      {
         this.removieData();
         this.contentText.htmlText = param1;
      }
      
      private function goToUrl(param1:MouseEvent) : void
      {
         switch(this._data.url)
         {
            case "gamewindow_huodong_1":
               API.ui.content.setDOShow(UIConfig.PRIZE_WINDOW_F,true);
               if(API.ui.content.prizeWindow)
               {
                  API.ui.content.prizeWindow.changeUpdateLevelTab();
               }
               break;
            case "gamewindow_huodong_2":
               API.ui.content.setDOShow(UIConfig.PRIZE_WINDOW_F,true);
               if(API.ui.content.prizeWindow)
               {
                  API.ui.content.prizeWindow.changeOnlineTab();
               }
               break;
            case "gamewindow_huodong_3":
               API.ui.content.setDOShow(UIConfig.PRIZE_WINDOW_F,true);
               if(API.ui.content.prizeWindow)
               {
                  API.ui.content.prizeWindow.changeUpdateHuodongTab();
               }
               break;
            case "gamewindow_huodong_4":
               API.ui.content.setDOShow(UIConfig.PRIZE_WINDOW_F,true);
               if(API.ui.content.prizeWindow)
               {
                  API.ui.content.prizeWindow.changeUpdateActivityTab();
               }
               break;
            case "gamewindow_huodong_5":
               API.ui.content.setDOShow(UIConfig.PRIZE_WINDOW_F,true);
               if(API.ui.content.prizeWindow)
               {
                  API.ui.content.prizeWindow.changeUpdateXinFuTab();
               }
               break;
            default:
               Util.goURL(this._data.url,"_blank");
         }
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         this.removieData();
         if(this.bg.hasEventListener(Event.COMPLETE))
         {
            this.bg.removeEventListener(Event.COMPLETE,this.bgComplete);
         }
         super.onCloseBtnClick(param1);
      }
      
      private function bgComplete(param1:Event) : void
      {
         Sprite(background).addChild(this.bg);
         this.completebg();
      }
      
      public function removieData() : void
      {
         this._data = null;
         this.contentText.text = "";
         this.contentText.htmlText = "";
      }
   }
}

