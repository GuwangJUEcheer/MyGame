package com.mxw.map.renders
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.language.CNCore;
   import com.mxw.common.gameCommon.utils.Util;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.Style;
   import com.mxw.common.ui.aLayer.ALayerType;
   import com.mxw.common.ui.aLayer.IALayerItem;
   import com.mxw.map.MapTool;
   import com.mxw.map.data.Portal;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.filters.GlowFilter;
   import flash.geom.Point;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   
   public class PortalRender extends MovieClip implements IALayerItem
   {
      
      protected var _aLayerIndex:int;
      
      private var _tf:TextField;
      
      private var _suggestLevelTf:TextField;
      
      protected var _inLayerNow:Boolean = false;
      
      public var data:Portal;
      
      private var _portalEnabled:Boolean = true;
      
      public var index:int;
      
      private var _msgUnable:String;
      
      public var image:*;
      
      protected var _aLayerDepth:int;
      
      public function PortalRender(param1:Portal, param2:int = -1)
      {
         super();
         this.data = param1;
         this.index = param2;
         this.render();
         if([2,7,10].indexOf(param1.pt) == -1)
         {
            visible = false;
         }
         addEventListener(MouseEvent.CLICK,this.onclickPortal);
         this.addEvents(true);
      }
      
      public function set aLayerIndex(param1:int) : void
      {
         this._aLayerIndex = param1;
      }
      
      public function get inLayerNow() : Boolean
      {
         return this._inLayerNow;
      }
      
      protected function render() : void
      {
         var _loc1_:TextFormat = null;
         var _loc2_:Object = null;
         var _loc3_:TextFormat = null;
         this.image = MapTool.getPortal(this.data.pt);
         addChild(this.image);
         if([2,7].indexOf(this.data.pt) != -1)
         {
            this._tf = new TextField();
            this._tf.multiline = this._tf.wordWrap = false;
            this._tf.autoSize = TextFieldAutoSize.LEFT;
            this._tf.mouseEnabled = false;
            this._tf.selectable = false;
            this._tf.filters = Util.getFilter();
            _loc1_ = new TextFormat();
            _loc1_.font = CN.COMMON_FONT;
            _loc1_.size = 12;
            _loc1_.color = 16777215;
            _loc1_.align = TextFormatAlign.LEFT;
            this._tf.defaultTextFormat = _loc1_;
            this._tf.setTextFormat(_loc1_);
            addChild(this._tf);
            if(Config.RUN_MODE == Config.RUN_MODE_DEBUG)
            {
               this._tf.text = StringTool.getMapString(this.data.tm) + ":" + this.index;
            }
            else
            {
               this._tf.text = StringTool.getMapString(this.data.tm);
            }
            this._tf.y = 10;
            this._tf.x = -this._tf.textWidth / 2;
         }
         if([2,7].indexOf(this.data.pt) != -1)
         {
            _loc2_ = StringTool.IsMapAMainMap(this.data.tm);
            if(Boolean(_loc2_ != null) && Boolean(_loc2_.farmLevel) && _loc2_.farmLevel.length > 1)
            {
               this._suggestLevelTf = new TextField();
               this._suggestLevelTf.multiline = this._suggestLevelTf.wordWrap = false;
               this._suggestLevelTf.autoSize = TextFieldAutoSize.LEFT;
               this._suggestLevelTf.mouseEnabled = false;
               this._suggestLevelTf.selectable = false;
               this._suggestLevelTf.filters = Util.getFilter();
               _loc3_ = new TextFormat();
               _loc3_.font = CN.COMMON_FONT;
               _loc3_.size = 12;
               _loc3_.color = 16577692;
               _loc3_.align = TextFormatAlign.LEFT;
               this._suggestLevelTf.defaultTextFormat = _loc3_;
               this._suggestLevelTf.setTextFormat(_loc3_);
               addChild(this._suggestLevelTf);
               this._suggestLevelTf.text = _loc2_.farmLevel;
               this._suggestLevelTf.y = 28;
               this._suggestLevelTf.x = -this._suggestLevelTf.textWidth / 2;
            }
         }
      }
      
      private function addEvents(param1:Boolean) : void
      {
         if(param1 && !hasEventListener(MouseEvent.MOUSE_OVER))
         {
            addEventListener(MouseEvent.MOUSE_OVER,this.onOverPortal);
            addEventListener(MouseEvent.MOUSE_OUT,this.onOutPortal);
         }
         if(!param1 && hasEventListener(MouseEvent.MOUSE_OVER))
         {
            removeEventListener(MouseEvent.MOUSE_OVER,this.onOverPortal);
            removeEventListener(MouseEvent.MOUSE_OUT,this.onOutPortal);
         }
      }
      
      public function set inLayerNow(param1:Boolean) : void
      {
         this._inLayerNow = param1;
      }
      
      public function tick(param1:int) : void
      {
         if(Boolean(this.image) && Boolean(this.image.tick))
         {
            this.image.tick(param1);
         }
      }
      
      private function onOverPortal(param1:MouseEvent) : void
      {
         this.handleOverMe();
      }
      
      public function globalClick() : void
      {
         this.clickMe();
      }
      
      public function set msgUnable(param1:String) : void
      {
         this._msgUnable = param1;
      }
      
      public function checkOverMe(param1:Number, param2:Number) : Boolean
      {
         var _loc3_:Point = globalToLocal(new Point(param1,param2));
         return Math.abs(_loc3_.x) < 45 && _loc3_.y > -180 && _loc3_.y <= 0;
      }
      
      public function get portalEnabled() : Boolean
      {
         return this._portalEnabled;
      }
      
      public function get foothodY() : int
      {
         return 0;
      }
      
      private function onOutPortal(param1:MouseEvent) : void
      {
         this.handleOutMe();
      }
      
      public function handleOutMe() : void
      {
         this.image.filters = [];
      }
      
      private function clickMe() : void
      {
         if(this.data.pt == 10 || this.data.pt != 10 && this._portalEnabled)
         {
            API.player.player_moveToPortal(this.data);
         }
         else
         {
            API.ui.addNotice(CNCore.DOOR_NO_ENTRAY_MONSTER);
         }
      }
      
      public function get aLayerIndex() : int
      {
         return this._aLayerIndex;
      }
      
      public function get aLayerType() : int
      {
         return ALayerType.TOP;
      }
      
      public function get aLayerDepth() : int
      {
         return this._aLayerDepth;
      }
      
      public function get msgUnable() : String
      {
         return this._msgUnable;
      }
      
      private function onclickPortal(param1:MouseEvent) : void
      {
         this.clickMe();
      }
      
      public function handleOverMe() : void
      {
         if(this._portalEnabled)
         {
            this.image.filters = [new GlowFilter(16777215,1,6,6,5)];
         }
      }
      
      public function set aLayerDepth(param1:int) : void
      {
         this._aLayerDepth = param1;
      }
      
      public function set portalEnabled(param1:Boolean) : void
      {
         if(param1 == this._portalEnabled)
         {
            return;
         }
         this._portalEnabled = param1;
         if(this._portalEnabled)
         {
            this.msgUnable = null;
            this.image.filters = [];
            this.addEvents(true);
         }
         else
         {
            this.image.filters = Style.getDisableFilter();
            this.addEvents(false);
         }
      }
   }
}

