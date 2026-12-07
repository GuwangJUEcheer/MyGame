package com.mxw.common.ui
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.utils.Util;
   import com.mxw.uifl.utils.TraceUtil;
   import flash.display.Graphics;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   
   public class GeneralInternalLoading extends Sprite
   {
      
      private var _loadingContainer:Sprite;
      
      private var _percent:int;
      
      private var _loadingMask:Sprite;
      
      private var _tf:TextField;
      
      private var _loadingBg:MovieClip;
      
      private var _loading:MovieClip;
      
      public function GeneralInternalLoading()
      {
         super();
         this.mouseEnabled = this.mouseChildren = false;
         this.initUI();
      }
      
      public function get percent() : int
      {
         return this._percent;
      }
      
      public function set percent(param1:int) : void
      {
         param1 = Math.min(100,Math.max(0,param1));
         this._percent = param1;
         this.drawMask();
      }
      
      public function get text() : String
      {
         return this._tf.text;
      }
      
      private function drawMask() : void
      {
         var _loc1_:Graphics = this._loadingMask.graphics;
         _loc1_.clear();
         _loc1_.beginFill(0);
         _loc1_.drawRect(0,0,20 + 140 * this._percent / 100,20);
         _loc1_.endFill();
      }
      
      private function initUI() : void
      {
         this._loadingContainer = new Sprite();
         addChild(this._loadingContainer);
         this._loadingContainer.x = -90;
         this._loadingContainer.y = -10;
         TraceUtil.debugTrace(ApplicationDomain.currentDomain.getDefinition("GeneralLoadingBg_Skin"));
         this._loadingBg = InstanceManager.createInstance("GeneralLoadingBg_Skin");
         this._loadingContainer.addChild(this._loadingBg);
         this._loading = InstanceManager.createInstance("GeneralLoading_Skin");
         this._loadingContainer.addChild(this._loading);
         this._loadingMask = new Sprite();
         this._loadingContainer.addChild(this._loadingMask);
         this._loading.mask = this._loadingMask;
         this.drawMask();
         this._tf = new TextField();
         this._tf.selectable = this._tf.mouseEnabled = false;
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.align = TextFormatAlign.CENTER;
         _loc1_.font = CN.COMMON_FONT;
         _loc1_.size = 12;
         _loc1_.color = 65280;
         this._tf.defaultTextFormat = _loc1_;
         this._tf.setTextFormat(_loc1_);
         this._loadingContainer.addChild(this._tf);
         this._tf.width = 140;
         this._tf.x = 20;
         this._tf.y = -10;
         this._tf.filters = Util.getFilter();
      }
      
      public function set text(param1:String) : void
      {
         this._tf.text = param1;
      }
   }
}

