package com.mxw.common.ui.aLayer
{
   public dynamic class ALayer extends Array
   {
      
      public var topIndex:int = 0;
      
      public var rankIndex:int = 0;
      
      protected var _index:int;
      
      public function ALayer(param1:int)
      {
         super();
         this._index = param1;
      }
      
      public function get index() : int
      {
         return this._index;
      }
      
      public function removeChild(param1:IALayerItem) : void
      {
         ALayerManager.getInstance().removeChildPrivate(this,param1);
      }
      
      public function addChild(param1:IALayerItem) : void
      {
         ALayerManager.getInstance().addChild(this,param1);
      }
      
      public function clear() : void
      {
         length = this.rankIndex = this.topIndex = 0;
      }
      
      public function layerUp(param1:IALayerItem) : void
      {
         this.addChild(param1);
      }
   }
}

