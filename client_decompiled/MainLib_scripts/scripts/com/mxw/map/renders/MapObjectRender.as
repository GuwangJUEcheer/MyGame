package com.mxw.map.renders
{
   import com.mxw.common.gameCommon.display.FrameQueueAnimation;
   import com.mxw.common.ui.aLayer.ALayerType;
   import com.mxw.common.ui.aLayer.IALayerItem;
   import com.mxw.map.MapTool;
   import com.mxw.map.data.MapObject;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.text.TextField;
   
   public class MapObjectRender extends MovieClip implements IALayerItem
   {
      
      protected var _aLayerIndex:int;
      
      public var image:DisplayObject;
      
      protected var _inLayerNow:Boolean = false;
      
      public var data:MapObject;
      
      public var txt:TextField;
      
      protected var _aLayerDepth:int;
      
      public function MapObjectRender(param1:MapObject)
      {
         super();
         this.data = param1;
         this.mouseChildren = this.mouseEnabled = false;
         this.render();
      }
      
      public function get aLayerIndex() : int
      {
         return this._aLayerIndex;
      }
      
      public function set aLayerIndex(param1:int) : void
      {
         this._aLayerIndex = param1;
      }
      
      public function get inLayerNow() : Boolean
      {
         return this._inLayerNow;
      }
      
      public function set inLayerNow(param1:Boolean) : void
      {
         this._inLayerNow = param1;
      }
      
      protected function render() : void
      {
         this.image = MapTool.getObj(this.data.oS,this.data.l0,this.data.l1,this.data.l2);
         addChild(this.image);
         this.image.scaleX = this.data.f == 1 ? -1 : 1;
      }
      
      public function get aLayerType() : int
      {
         return ALayerType.BOTTOM;
      }
      
      public function tick(param1:int) : void
      {
         (this.image as FrameQueueAnimation).tick(param1);
      }
      
      public function set aLayerDepth(param1:int) : void
      {
         this._aLayerDepth = param1;
      }
      
      public function get foothodY() : int
      {
         return 0;
      }
      
      public function get aLayerDepth() : int
      {
         return this._aLayerDepth;
      }
      
      public function get tickable() : Boolean
      {
         return this.image is FrameQueueAnimation;
      }
      
      public function get mapZ() : int
      {
         return this.data.z;
      }
   }
}

