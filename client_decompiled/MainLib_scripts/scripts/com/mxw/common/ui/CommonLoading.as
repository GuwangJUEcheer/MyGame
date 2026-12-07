package com.mxw.common.ui
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import flash.display.DisplayObjectContainer;
   import flash.display.Loader;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.net.URLRequest;
   import flash.system.ApplicationDomain;
   import gs.TweenLite;
   
   public class CommonLoading extends Sprite
   {
      
      public var container:DisplayObjectContainer;
      
      private var _level:int;
      
      private var _fadeIning:Boolean = false;
      
      protected var _percent:Number;
      
      private var imagedLoaded:Boolean = false;
      
      private var _autoFadeOut:Boolean = false;
      
      private var _show:Boolean = false;
      
      private var _bg:MovieClip = null;
      
      private var _progressBar:*;
      
      public function CommonLoading()
      {
         super();
         this.initUi();
      }
      
      public static function getInstance() : CommonLoading
      {
         return InstanceManager.createSingletonInstance(CommonLoading) as CommonLoading;
      }
      
      public function get autoFadeOut() : Boolean
      {
         return this._autoFadeOut;
      }
      
      public function set autoFadeOut(param1:Boolean) : void
      {
         this._autoFadeOut = param1;
      }
      
      private function initUi() : void
      {
         var _loc1_:Class = ApplicationDomain.currentDomain.getDefinition("com.mxw.common.ui.progress.ProgressBar") as Class;
         this._progressBar = new _loc1_();
         addChild(this._progressBar);
         this.tihuanLogo();
      }
      
      public function set level(param1:int) : void
      {
         this._level = param1;
         this.loadImage();
      }
      
      public function get fadeIning() : Boolean
      {
         return this._fadeIning;
      }
      
      public function hide() : void
      {
         if(Boolean(this.container) && this.container.contains(this))
         {
            this.container.removeChild(this);
         }
      }
      
      public function set bgAlpha(param1:Number) : void
      {
         this._bg.alpha = param1;
      }
      
      private function loadImage() : void
      {
         if(!this.imagedLoaded && this._level > 10)
         {
            this.imagedLoaded = true;
            this._progressBar.loadImage(Config.BASE_URL + "images/progressBar/");
         }
      }
      
      public function fadeIn(param1:Boolean = false) : void
      {
         this.show();
         this.bgAlpha = 0;
         this._fadeIning = true;
         this._autoFadeOut = param1;
         TweenLite.to(this,2,{
            "bgAlpha":1,
            "onComplete":this.fadeInComplete
         });
      }
      
      public function fadeInComplete() : void
      {
         this._fadeIning = false;
         if(this._autoFadeOut || API.swfCal.getNumSwfToLoad() == 0)
         {
            this.fadeOut();
         }
      }
      
      public function getbg() : MovieClip
      {
         return this._bg;
      }
      
      private function positionItems() : void
      {
         this._progressBar.x = Config.STAGE_WIDTH / 2;
         this._progressBar.y = Config.STAGE_HEIGHT * 3 / 5;
      }
      
      public function hideTishi() : void
      {
         this._progressBar.hideTishi();
      }
      
      public function get bgAlpha() : Number
      {
         return this._bg.alpha;
      }
      
      public function set str(param1:String) : void
      {
         this._progressBar.str = param1;
      }
      
      public function setProgress(param1:Number) : void
      {
         if(isNaN(param1))
         {
            param1 = 0;
         }
         this._progressBar.value = param1;
         this.positionItems();
      }
      
      public function fadeOut() : void
      {
         if(contains(this._progressBar))
         {
            removeChild(this._progressBar);
         }
         TweenLite.to(this,this.bgAlpha * 2,{
            "bgAlpha":0,
            "onComplete":this.completeFadeOut
         });
      }
      
      public function resize() : void
      {
         if(this._bg)
         {
            this._bg.width = Config.STAGE_WIDTH;
            this._bg.height = Config.STAGE_HEIGHT;
         }
         if(this._progressBar)
         {
            this.positionItems();
         }
      }
      
      public function completeFadeOut() : void
      {
         this.hide();
      }
      
      private function tihuanLogo() : void
      {
         var _loc1_:Loader = null;
         if(Config.useParnterLogo == 1)
         {
            _loc1_ = new Loader();
            _loc1_.load(new URLRequest(Config.BASE_URL + "logo/" + Config.partner + ".png"));
            this._progressBar.replaceLoading(_loc1_);
         }
      }
      
      public function show() : void
      {
         if(!this._bg)
         {
            this._bg = InstanceManager.createSingletonInstance(GameBack1);
         }
         this._bg.width = Config.STAGE_WIDTH;
         this._bg.height = Config.STAGE_HEIGHT;
         addChildAt(this._bg,0);
         addChild(this._progressBar);
         if(this.container)
         {
            this.container.addChild(this);
         }
         this.loadImage();
      }
   }
}

