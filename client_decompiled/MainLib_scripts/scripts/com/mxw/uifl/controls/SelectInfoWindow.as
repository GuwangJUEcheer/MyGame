package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.yiZhi.YiZhiManager;
   import fl.containers.ScrollPane;
   import fl.controls.ScrollPolicy;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   
   public class SelectInfoWindow extends UIWindow
   {
      
      private static const MAX_ROW_COUNT:int = 1000;
      
      private var noticeArr_data:Array;
      
      private var noticeContainer:Sprite;
      
      private var tabBtn1:MButton3;
      
      private var tabBtn2:MButton3;
      
      private var tabBtn3:MButton3;
      
      private var tabBtn4:MButton3;
      
      private var charInfoArr_data:Array;
      
      private var tabTitleTf:TextField;
      
      private var isFirstClickTab3:Boolean;
      
      private var charInfoArr:Array;
      
      private var curTabBtn:MButton3;
      
      private var noticeArr:Array;
      
      private var scrollPaneShop:ScrollPane;
      
      private var shouyiContainer:Sprite;
      
      private var charInfoContainer:Sprite;
      
      public function SelectInfoWindow()
      {
         super(600,500);
         this.init();
      }
      
      private function onClickBtn(param1:MouseEvent) : void
      {
         if(this.curTabBtn)
         {
            this.curTabBtn.enabled = true;
         }
         this.curTabBtn = param1.target as MButton3;
         this.curTabBtn.enabled = false;
         switch(param1.target)
         {
            case this.tabBtn1:
               this.scrollPaneShop.source = this.shouyiContainer;
               this.tabTitleTf.text = CN.PROCEEDS_EVERYDAY;
               break;
            case this.tabBtn2:
               this.tabTitleTf.text = CN.MATTER_NOTICE;
               this.scrollPaneShop.source = this.noticeContainer;
               break;
            case this.tabBtn3:
               if(!this.isFirstClickTab3)
               {
                  this.isFirstClickTab3 = true;
                  this.setCharInfoDataAll();
               }
               this.tabTitleTf.text = CN.MATTER_INFO;
               this.scrollPaneShop.source = this.charInfoContainer;
         }
         this.updateChatScrollPane();
      }
      
      private function updateChatScrollPane() : void
      {
         this.scrollPaneShop.update();
         if(Boolean(this.scrollPaneShop) && Boolean(this.scrollPaneShop.stage))
         {
            this.scrollPaneShop.verticalScrollPosition = this.scrollPaneShop.maxVerticalScrollPosition;
         }
      }
      
      private function init() : void
      {
         var _loc1_:Sprite = null;
         var _loc2_:Sprite = null;
         var _loc3_:Sprite = null;
         this.noticeArr = [];
         this.noticeArr_data = [];
         this.charInfoArr = [];
         this.charInfoArr_data = [];
         title = CN.SELECTINFO_WINDOW_TITLE;
         _loc1_ = new MYellow_background();
         _loc1_.x = 6;
         _loc1_.y = 39;
         _loc1_.width = background.width - 12;
         _loc1_.height = background.height - 43;
         addChild(_loc1_);
         _loc2_ = new MPane_background();
         _loc2_.x = 11;
         _loc2_.y = 63;
         _loc2_.width = _loc1_.width - 10;
         _loc2_.height = _loc1_.height - 30;
         addChild(_loc2_);
         this.tabBtn1 = new MTabButtonF();
         this.tabBtn1.x = 18;
         this.tabBtn1.y = 43;
         this.tabBtn1.isScale9Grid = false;
         this.tabBtn1.width = UIConfig.btn_width_four;
         this.tabBtn1.text = CN.PROCEEDS_EVERYDAY;
         this.tabBtn1.addEventListener(MouseEvent.CLICK,this.onClickBtn);
         this.tabBtn1.visible = false;
         addChild(this.tabBtn1);
         this.tabBtn2 = new MTabButtonF();
         this.tabBtn2.x = this.tabBtn1.x;
         this.tabBtn2.y = 43;
         this.tabBtn2.isScale9Grid = false;
         this.tabBtn2.width = UIConfig.btn_width_four;
         this.tabBtn2.text = CN.SERVER_NOTICE;
         this.tabBtn2.addEventListener(MouseEvent.CLICK,this.onClickBtn);
         addChild(this.tabBtn2);
         this.tabBtn3 = new MTabButtonF();
         this.tabBtn3.x = this.tabBtn2.x + this.tabBtn2.width;
         this.tabBtn3.y = 43;
         this.tabBtn3.isScale9Grid = false;
         this.tabBtn3.width = UIConfig.btn_width_four;
         this.tabBtn3.text = CN.CHAT_INFO;
         this.tabBtn3.addEventListener(MouseEvent.CLICK,this.onClickBtn);
         addChild(this.tabBtn3);
         this.tabBtn4 = new MTabButtonF();
         this.tabBtn4.x = this.tabBtn3.x + this.tabBtn3.width;
         this.tabBtn4.y = 43;
         this.tabBtn4.isScale9Grid = false;
         this.tabBtn4.width = UIConfig.btn_width_four;
         this.tabBtn4.text = LangUtil.get("INFOWINDOW_GEREN_CHENGJIU");
         this.tabBtn4.addEventListener(MouseEvent.CLICK,this.showChengJiuHandler);
         addChild(this.tabBtn4);
         this.curTabBtn = this.tabBtn2;
         this.curTabBtn.enabled = false;
         this.shouyiContainer = new Sprite();
         this.noticeContainer = new Sprite();
         this.charInfoContainer = new Sprite();
         this.tabTitleTf = new TextField();
         this.tabTitleTf.textColor = UIConfig.UI_ORANGE;
         this.tabTitleTf.filters = BaseUtil.getGlowFilter();
         this.tabTitleTf.text = CN.MATTER_NOTICE;
         this.tabTitleTf.x = 6;
         this.tabTitleTf.y = _loc2_.y + 2;
         this.tabTitleTf.width = _loc1_.width;
         this.tabTitleTf.height = 20;
         this.tabTitleTf.autoSize = TextFieldAutoSize.CENTER;
         this.tabTitleTf.mouseEnabled = false;
         this.tabTitleTf.selectable = false;
         addChild(this.tabTitleTf);
         _loc3_ = new LineHPicF();
         _loc3_.x = _loc2_.x;
         _loc3_.y = this.tabTitleTf.y + this.tabTitleTf.height;
         _loc3_.width = _loc2_.width;
         addChild(_loc3_);
         this.scrollPaneShop = new ScrollPane();
         this.scrollPaneShop.x = 14;
         this.scrollPaneShop.y = 87;
         this.scrollPaneShop.width = _loc2_.width - 8;
         this.scrollPaneShop.height = _loc2_.height - 30;
         this.scrollPaneShop.source = this.noticeContainer;
         this.scrollPaneShop.verticalScrollPolicy = ScrollPolicy.ON;
         this.scrollPaneShop.horizontalScrollPolicy = ScrollPolicy.OFF;
         addChild(this.scrollPaneShop);
         this.scrollPaneShop.update();
      }
      
      private function setCharInfoDataAll() : void
      {
         this.charInfoArr_data = API.dataCenter.selectInfoWindowCharInfoData;
         var _loc1_:int = int(this.charInfoArr_data.length);
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            this.setCharInfoData(this.charInfoArr_data[_loc2_],false);
            _loc2_++;
         }
         this.doLayout(this.charInfoArr);
      }
      
      private function showChengJiuHandler(param1:Event) : void
      {
         API.ui.content.setEfforDesignationWindowVisible();
      }
      
      private function doLayout(param1:Array) : void
      {
         var _loc2_:Number = NaN;
         var _loc3_:Number = NaN;
         var _loc4_:Number = NaN;
         var _loc7_:TextField = null;
         var _loc5_:int = int(param1.length);
         var _loc6_:int = 0;
         while(_loc6_ < _loc5_)
         {
            _loc7_ = param1[_loc6_];
            if(_loc6_ > 0)
            {
               _loc3_ = (param1[_loc6_ - 1] as TextField).numLines * 18;
               _loc4_ = (param1[_loc6_ - 1] as TextField).y;
               _loc2_ += _loc3_;
            }
            else
            {
               _loc3_ = 0;
               _loc4_ = 0;
               _loc2_ += (param1[_loc6_] as TextField).numLines * 18;
            }
            _loc7_.y = _loc4_ + _loc3_;
            _loc6_++;
         }
         this.updateChatScrollPane();
      }
      
      public function removeData() : void
      {
         var _loc1_:DisplayObject = null;
         var _loc2_:DisplayObject = null;
         this.noticeArr_data = [];
         this.charInfoArr_data = [];
         while(this.noticeContainer.numChildren != 0)
         {
            _loc1_ = this.noticeContainer.getChildAt(0);
            this.noticeContainer.removeChild(_loc1_);
            _loc1_ = null;
         }
         while(this.charInfoContainer.numChildren != 0)
         {
            _loc2_ = this.charInfoContainer.getChildAt(0);
            this.charInfoContainer.removeChild(_loc2_);
            _loc2_ = null;
         }
      }
      
      public function addNotice(param1:String, param2:Boolean = true) : void
      {
         var _loc6_:DisplayObject = null;
         var _loc3_:String = param1;
         var _loc4_:TextField = new TextField();
         _loc4_.width = this.scrollPaneShop.width - 20;
         _loc4_.wordWrap = true;
         _loc4_.multiline = true;
         param1 = YiZhiManager.getInstance().fitrateYIZHIString(_loc3_);
         param1 = BaseUtil.fitrateURLString(param1);
         _loc4_.htmlText = param1;
         var _loc5_:TextField = new TextField();
         this.setFormat(_loc5_);
         _loc5_.width = _loc4_.width;
         if(_loc4_.numLines > 1)
         {
            _loc5_.height = _loc4_.textHeight + 10;
         }
         else
         {
            _loc5_.height = _loc4_.textHeight + 4;
         }
         _loc5_.wordWrap = true;
         _loc5_.multiline = true;
         _loc5_.htmlText = param1;
         this.noticeContainer.addChild(_loc5_);
         this.noticeArr.push(_loc5_);
         if(this.noticeArr.length > MAX_ROW_COUNT)
         {
            this.noticeArr.shift();
            _loc6_ = this.noticeContainer.getChildAt(0);
            this.noticeContainer.removeChild(_loc6_);
            _loc6_ = null;
         }
         if(param2)
         {
            this.doLayout(this.noticeArr);
         }
      }
      
      override public function initWindow() : void
      {
         this.setData();
      }
      
      public function setCharInfoData(param1:String, param2:Boolean = true) : void
      {
         var _loc5_:DisplayObject = null;
         var _loc3_:TextField = new TextField();
         _loc3_.width = this.scrollPaneShop.width - 20;
         _loc3_.wordWrap = true;
         _loc3_.multiline = true;
         _loc3_.htmlText = param1;
         var _loc4_:TextField = new TextField();
         this.setFormat(_loc4_);
         _loc4_.width = _loc3_.width;
         if(_loc3_.numLines > 1)
         {
            _loc4_.height = _loc3_.textHeight + 10;
         }
         else
         {
            _loc4_.height = _loc3_.textHeight + 4;
         }
         _loc4_.htmlText = "<font color=\"#ffffff\">" + _loc3_.text + "</font>";
         this.charInfoContainer.addChild(_loc4_);
         this.charInfoArr.push(_loc4_);
         if(this.charInfoArr.length > MAX_ROW_COUNT)
         {
            this.charInfoArr.shift();
            _loc5_ = this.charInfoContainer.getChildAt(0);
            this.charInfoContainer.removeChild(_loc5_);
            _loc5_ = null;
         }
         if(param2)
         {
            this.doLayout(this.charInfoArr);
         }
      }
      
      public function showNotice() : void
      {
      }
      
      private function setFormat(param1:TextField) : void
      {
         var _loc2_:TextFormat = new TextFormat(CN.COMMON_FONT,12,16777215,false,null,null,null,null,TextFormatAlign.LEFT);
         _loc2_.leading = 6;
         param1.setTextFormat(_loc2_);
         param1.defaultTextFormat = _loc2_;
         param1.wordWrap = true;
         param1.multiline = true;
         param1.selectable = false;
      }
      
      public function setData() : void
      {
         this.noticeArr_data = API.dataCenter.selectInfoWindowNoticeData;
         var _loc1_:int = int(this.noticeArr_data.length);
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            this.addNotice(this.noticeArr_data[_loc2_],false);
            _loc2_++;
         }
         this.doLayout(this.noticeArr);
      }
   }
}

