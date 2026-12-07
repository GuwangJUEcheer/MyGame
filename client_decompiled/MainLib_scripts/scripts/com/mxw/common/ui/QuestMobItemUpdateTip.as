package com.mxw.common.ui
{
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import flash.display.DisplayObjectContainer;
   import flash.display.Sprite;
   import flash.filters.GlowFilter;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   import gs.TweenLite;
   
   public class QuestMobItemUpdateTip extends Sprite
   {
      
      public var container:DisplayObjectContainer;
      
      private var _fadeIning:Boolean = false;
      
      private var _tfTip:TextField;
      
      private var _crtCloseTimeOut:int = -1;
      
      public function QuestMobItemUpdateTip()
      {
         super();
         this.initUi();
      }
      
      public static function getInstance() : QuestMobItemUpdateTip
      {
         return InstanceManager.createSingletonInstance(QuestMobItemUpdateTip) as QuestMobItemUpdateTip;
      }
      
      private function fadeOutComplete() : void
      {
         if(Boolean(this.container) && this.container.contains(this))
         {
            this.container.removeChild(this);
         }
      }
      
      public function showTip(param1:String) : void
      {
         this._tfTip.text = CN.PROM_MID_MOB + param1;
         this.positionItems();
         this.fadeIn();
      }
      
      private function fadeIn() : void
      {
         if(this.container)
         {
            this.container.addChild(this);
         }
         this._fadeIning = true;
         TweenLite.to(this,0.5 * (1 - this.tfAlpha),{
            "tfAlpha":1,
            "onComplete":this.fadeInComplete
         });
      }
      
      private function initUi() : void
      {
         this._tfTip = new TextField();
         addChild(this._tfTip);
         this._tfTip.selectable = this._tfTip.mouseEnabled = false;
         this._tfTip.autoSize = TextFieldAutoSize.LEFT;
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.font = CN.COMMON_FONT;
         _loc1_.size = 18;
         _loc1_.color = 15785222;
         this._tfTip.defaultTextFormat = _loc1_;
         this._tfTip.setTextFormat(_loc1_);
         this._tfTip.filters = [new GlowFilter(0,1,2,2,4)];
      }
      
      public function get tfAlpha() : Number
      {
         return this._tfTip.alpha;
      }
      
      private function fadeOut() : void
      {
         TweenLite.to(this,this.tfAlpha * 0.5,{
            "tfAlpha":0,
            "onComplete":this.fadeOutComplete
         });
      }
      
      private function positionItems() : void
      {
         this._tfTip.x = Config.STAGE_WIDTH / 2 - this._tfTip.textWidth / 2;
         this._tfTip.y = Config.STAGE_HEIGHT / 3 - this._tfTip.textHeight / 2;
      }
      
      public function set tfAlpha(param1:Number) : void
      {
         this._tfTip.alpha = param1;
      }
      
      public function fadeInComplete() : void
      {
         this._fadeIning = false;
         if(this._crtCloseTimeOut != -1)
         {
            clearTimeout(this._crtCloseTimeOut);
            this._crtCloseTimeOut = -1;
         }
         this._crtCloseTimeOut = setTimeout(this.fadeOut,2000);
      }
   }
}

