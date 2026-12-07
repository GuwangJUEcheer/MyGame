package com.mxw.map.renders
{
   import com.mxw.common.ui.aLayer.ALayerType;
   import com.mxw.common.ui.aLayer.IALayerItem;
   import com.mxw.map.MapTool;
   import com.mxw.map.data.MapTile;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.text.TextField;
   
   public class MapTileRender extends MovieClip implements IALayerItem
   {
      
      protected var _aLayerIndex:int;
      
      public var image:DisplayObject;
      
      protected var _inLayerNow:Boolean = false;
      
      public var data:MapTile;
      
      public var txt:TextField;
      
      protected var _aLayerDepth:int;
      
      public function MapTileRender(param1:MapTile)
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
         this.image = MapTool.getTile(this.data.tS,this.data.u,this.data.no);
         addChild(this.image);
      }
      
      public function get aLayerType() : int
      {
         return ALayerType.BOTTOM;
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
      
      public function get mapZ() : Number
      {
         return this.data.z;
      }
   }
}

