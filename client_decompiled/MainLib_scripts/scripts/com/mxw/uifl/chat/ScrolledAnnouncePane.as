package com.mxw.uifl.chat
{
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.Util;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.yiZhi.YiZhiManager;
   import flash.display.Graphics;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.events.TimerEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.utils.Timer;
   
   public class ScrolledAnnouncePane extends Sprite
   {
      
      public static const WIDTH:int = 710;
      
      public static const HEIGHT:int = 20;
      
      private var container:Sprite;
      
      private var _bg:Shape;
      
      private var _nowScrolling:Boolean = false;
      
      private var _nowTfs:Array = new Array();
      
      private var _scrollTimer:Timer;
      
      private var _aryMsgs:Array = new Array();
      
      private var tfMask:Sprite;
      
      public function ScrolledAnnouncePane()
      {
         super();
         this.initUI();
      }
      
      private function onScrollTimer(param1:TimerEvent) : void
      {
         var _loc4_:TextField = null;
         var _loc5_:TextField = null;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         while(_loc3_ < this._nowTfs.length)
         {
            _loc4_ = this._nowTfs[_loc3_];
            _loc4_.x -= 2;
            if(_loc4_.x < -_loc4_.textWidth)
            {
               _loc2_++;
            }
            _loc3_++;
         }
         _loc3_ = 0;
         while(_loc3_ < _loc2_)
         {
            _loc5_ = this._nowTfs.shift();
            this.container.removeChild(_loc5_);
            _loc3_++;
         }
         if(this._nowTfs.length <= 0)
         {
            this._nowScrolling = false;
            this.container.removeChild(this._bg);
            this._scrollTimer.stop();
            this._scrollTimer.removeEventListener(TimerEvent.TIMER,this.onScrollTimer);
            this._scrollTimer = null;
         }
      }
      
      public function initUI() : void
      {
         this.mouseEnabled = this.mouseChildren = false;
         this.container = new Sprite();
         addChild(this.container);
         this.container.x = -WIDTH / 2;
         this.container.y = -HEIGHT;
         this.container.mouseEnabled = this.container.mouseChildren = false;
         this._bg = new Shape();
         var _loc1_:Graphics = this._bg.graphics;
         _loc1_.clear();
         _loc1_.beginFill(0,0.3);
         _loc1_.drawRect(0,0,WIDTH,HEIGHT);
         _loc1_.endFill();
         this.tfMask = new Sprite();
         _loc1_ = this.tfMask.graphics;
         _loc1_.clear();
         _loc1_.beginFill(0,1);
         _loc1_.drawRect(0,0,WIDTH,HEIGHT);
         _loc1_.endFill();
         addChild(this.tfMask);
         this.container.mask = this.tfMask;
         this.tfMask.x = this.container.x;
         this.tfMask.y = this.container.y;
      }
      
      public function position() : void
      {
         this.x = Config.STAGE_WIDTH / 2;
         this.y = Math.max(Config.STAGE_HEIGHT / 6,130);
      }
      
      private function addMsgWhileScrolling() : void
      {
         var _loc1_:TextField = null;
         var _loc2_:TextField = null;
         if(this._aryMsgs.length > 0 && this._nowScrolling)
         {
            _loc1_ = this.gettMsgTf(0);
            _loc2_ = this._nowTfs[this._nowTfs.length - 1];
            this._nowTfs.push(_loc1_);
            _loc1_.x = Math.max(WIDTH,_loc2_.x + _loc2_.textWidth + 100);
            this.container.addChild(_loc1_);
            this._aryMsgs = [];
         }
      }
      
      private function startScroll() : void
      {
         if(this._aryMsgs.length > 0 && !this._nowScrolling)
         {
            this.container.addChildAt(this._bg,0);
            this._nowScrolling = true;
            this.scrollFromFirstMsg();
         }
      }
      
      public function add(param1:String) : void
      {
         param1 ||= "";
         param1 = YiZhiManager.getInstance().fitrateYIZHIString(param1);
         param1 = BaseUtil.fitrateURLString(param1);
         this._aryMsgs.push(param1);
         if(!this._nowScrolling)
         {
            this.startScroll();
         }
         else
         {
            this.addMsgWhileScrolling();
         }
      }
      
      private function gettMsgTf(param1:int) : TextField
      {
         var _loc2_:TextField = new TextField();
         _loc2_.mouseEnabled = _loc2_.selectable = false;
         var _loc3_:TextFormat = new TextFormat();
         _loc2_.autoSize = TextFieldAutoSize.LEFT;
         _loc3_.color = 16777215;
         _loc3_.size = 18;
         _loc3_.font = CN.COMMON_FONT;
         _loc2_.defaultTextFormat = _loc3_;
         _loc2_.setTextFormat(_loc3_);
         _loc2_.htmlText = this._aryMsgs[param1];
         _loc2_.filters = Util.getFilter();
         return _loc2_;
      }
      
      private function scrollFromFirstMsg() : void
      {
         var _loc2_:TextField = null;
         var _loc3_:TextField = null;
         var _loc1_:int = 0;
         while(_loc1_ < this._aryMsgs.length)
         {
            _loc2_ = this.gettMsgTf(_loc1_);
            this._nowTfs.push(_loc2_);
            if(_loc1_ == 0)
            {
               _loc2_.x = WIDTH;
            }
            else
            {
               _loc3_ = this._nowTfs[_loc1_ - 1];
               _loc2_.x = Math.max(WIDTH,_loc3_.x + _loc3_.textWidth + 100);
            }
            this.container.addChild(_loc2_);
            _loc1_++;
         }
         this._aryMsgs = [];
         this._scrollTimer = new Timer(40);
         this._scrollTimer.addEventListener(TimerEvent.TIMER,this.onScrollTimer);
         this._scrollTimer.start();
      }
   }
}

